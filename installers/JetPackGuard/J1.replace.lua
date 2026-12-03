-- 🛡️ [JetGuard v1] anti-spam des remotes du jetpack (avant : un tricheur pouvait les spammer
--    sans limite → effets envoyés à TOUS les joueurs + sons créés en boucle = lag pour tout le serveur)
local jetBucket = {}
local function jetOk(player, key, cap, perSec)
	local k = player.UserId .. key
	local t = os.clock()
	local b = jetBucket[k]
	if not b then b = { n = cap, at = t } ; jetBucket[k] = b end
	b.n = math.min(cap, b.n + (t - b.at) * perSec)
	b.at = t
	if b.n < 1 then return false end
	b.n -= 1
	return true
end
local function ownLoopParts(player)   -- les sons de boucle de CE joueur (ils sont dans workspace, pas dans le perso)
	local out = {}
	for _, obj in ipairs(workspace:GetChildren()) do
		if obj.Name == "BoostLoopPart" then
			local w = obj:FindFirstChildOfClass("WeldConstraint")
			local p1 = w and w.Part1
			if not p1 or not p1.Parent or (player.Character and p1:IsDescendantOf(player.Character)) then
				table.insert(out, obj)
			end
		end
	end
	return out
end
Players.PlayerRemoving:Connect(function(p)
	for _, key in ipairs({ "sonic", "snd", "flame" }) do jetBucket[p.UserId .. key] = nil end
end)

sonicEvent.OnServerEvent:Connect(function(player, playerCFrame)
	if not playerCFrame or typeof(playerCFrame) ~= "CFrame" then
		return
	end
	if not jetOk(player, "sonic", 3, 1) then return end
	do   -- seulement avec le jetpack en main, et à l'endroit où il est vraiment
		local ch = player.Character
		local tl = ch and ch:FindFirstChildWhichIsA("Tool")
		local hd = tl and tl:FindFirstChild("Handle")
		local rp = ch and ch:FindFirstChild("HumanoidRootPart")
		if not (hd and hd:FindFirstChild("Sonic") and rp) then return end
		if (rp.Position - playerCFrame.Position).Magnitude > 150 then return end
	end

	sonicClientEvent:FireAllClients(playerCFrame)

