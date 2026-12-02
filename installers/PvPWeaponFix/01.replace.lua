Players.PlayerAdded:Connect(watchPlayerTools)

-- ════════════════════════════════════════════════════════════════════
-- 🛡️ [PvPDupFix v1] ANTI-DOUBLON DES ARMES D'ARÈNE
--   Causes corrigées :
--    1. Réapparition : si la copie automatique du StarterGear arrivait après 0,1 s,
--       le script redonnait TOUTES les armes, puis la copie arrivait → doublons.
--    2. giveGuns lancé 2 fois en même temps (entrée + VIP + arme de spin débloquée…) :
--       chacun donnait le kit complet → doublons.
--    3. Bazooka / M4A1 / Magnum44 pouvaient être LÂCHÉES (Backspace) puis ramassées.
--   Filet de sécurité : à chaque arme d'arène qui arrive, on garde UN exemplaire par nom
--   (celui en main d'abord). Coût : un petit parcours du sac, seulement à l'arrivée d'une arme.
-- ════════════════════════════════════════════════════════════════════
local function arenaDedupe(player)
	local seen = {}
	for _, holder in ipairs({ player.Character, player:FindFirstChildOfClass("Backpack") }) do
		if holder then
			for _, t in ipairs(holder:GetChildren()) do
				if t:IsA("Tool") and t:GetAttribute("ArenaWeapon") == true then
					if seen[t.Name] then
						pcall(function() t:Destroy() end)
					else
						seen[t.Name] = true
					end
				end
			end
		end
	end
	local sg = player:FindFirstChild("StarterGear")
	if sg then
		local g = {}
		for _, t in ipairs(sg:GetChildren()) do
			if t:IsA("Tool") and t:GetAttribute("ArenaWeapon") == true then
				if g[t.Name] then pcall(function() t:Destroy() end) else g[t.Name] = true end
			end
		end
	end
end
local dedupeQueued = {}
local function queueDedupe(player)
	if dedupeQueued[player] then return end
	dedupeQueued[player] = true
	task.defer(function()
		dedupeQueued[player] = nil
		if player.Parent then arenaDedupe(player) end
	end)
end
local function watchArenaDupes(player)
	local function hook(holder)
		if not holder then return end
		holder.ChildAdded:Connect(function(t)
			if t:IsA("Tool") and t:GetAttribute("ArenaWeapon") == true then queueDedupe(player) end
		end)
	end
	for _, c in ipairs(player:GetChildren()) do if c:IsA("Backpack") then hook(c) end end
	player.ChildAdded:Connect(function(c) if c:IsA("Backpack") then hook(c) end end)
	if player.Character then hook(player.Character) end
	player.CharacterAdded:Connect(hook)
	task.spawn(function()
		hook(player:FindFirstChild("StarterGear") or player:WaitForChild("StarterGear", 15))
	end)
end
Players.PlayerAdded:Connect(watchArenaDupes)
for _, p in ipairs(Players:GetPlayers()) do watchArenaDupes(p) end
Players.PlayerRemoving:Connect(function(p) dedupeQueued[p] = nil end)
