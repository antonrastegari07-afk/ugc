local adminFn  = ensure("RemoteFunction", "AdminBanReplay")

--════════════════════════════════════════════════════════════
-- 🌍 [BanReplay v4] MAP DU REPLAY — même méthode que l'écran de chargement
--   (LoaderStreamFocus) : le serveur ajoute à l'admin un 2e point de
--   chargement (AddReplicationFocus) sur une pièce invisible qui suit le
--   joueur du replay. Fiable même en streaming « Opportunistic », qui
--   décharge tout ce qui est loin de ton perso.
--   Seuls les admins peuvent le piloter ; il se retire tout seul en quittant
--   le replay, après 20 s sans nouvelles, ou quand l'admin part.
--════════════════════════════════════════════════════════════
local focusEv   = ensure("RemoteEvent", "AdminBanReplayFocus")
local rigFolder = ensure("Folder", "BanReplayRigs")   -- avatars du lecteur (ReplicatedStorage : jamais streamé)
local focusFolder = workspace:FindFirstChild("BanReplayFocus")
if not focusFolder then
	focusFolder = Instance.new("Folder")
	focusFolder.Name = "BanReplayFocus"
	focusFolder.Parent = workspace
end
local focus = {}   -- [player] = { part, last, at }
local function dropFocus(p)
	local f = focus[p]
	if not f then return end
	focus[p] = nil
	pcall(function() p:RemoveReplicationFocus(f.part) end)
	pcall(function() f.part:Destroy() end)
end
local function okPos(v)
	if typeof(v) ~= "Vector3" then return false end
	for _, c in ipairs({ v.X, v.Y, v.Z }) do
		if c ~= c or math.abs(c) > 1e5 then return false end
	end
	return true
end
focusEv.OnServerEvent:Connect(function(p, pos)
	if not ADMIN[p.UserId] then return end
	if pos == nil then dropFocus(p) return end
	if not okPos(pos) then return end
	local now = os.clock()
	local f = focus[p]
	if f and now - f.at < 0.2 then f.last = now return end   -- 5 déplacements / s max
	if not f then
		local part = Instance.new("Part")
		part.Name = "ReplayFocus_" .. p.UserId
		part.Size = Vector3.new(1, 1, 1)
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
		part.Transparency = 1
		part.CFrame = CFrame.new(pos)
		part.Parent = focusFolder
		f = { part = part, last = now, at = now }
		focus[p] = f
		local ok, err = pcall(function() p:AddReplicationFocus(part) end)
		if not ok then warn("[BanReplay] AddReplicationFocus a échoué : " .. tostring(err)) end
		task.spawn(function() pcall(function() p:RequestStreamAroundAsync(pos, 6) end) end)
		return
	end
	f.last, f.at = now, now
	f.part.CFrame = CFrame.new(pos)
end)
Players.PlayerRemoving:Connect(dropFocus)
task.spawn(function()
	while true do
		task.wait(5)
		local now = os.clock()
		for p, f in pairs(focus) do
			if not p.Parent or now - f.last > 20 then dropFocus(p) end
		end
	end
end)
