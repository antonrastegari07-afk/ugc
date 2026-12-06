	local streakWeapons = (_G.GetStreakTempWeapons   and _G.GetStreakTempWeapons(player.UserId))   or {}
	-- 🏆 [NewGunsAnim v3] TOP 100 du classement des kills → Mk47 Mutant pour ce 1v1 (perdu s'il sort du top)
	do
		local KILL_TOP_GUN = "Mk47 mutant"   -- nom EXACT du Tool (ServerStorage ▸ NewGuns)
		local okTop, inTop = pcall(function() return _G.IsInKillTop and _G.IsInKillTop(player.UserId) end)
		if okTop and inTop then
			local copy = {}
			for k, v in pairs(streakWeapons) do copy[k] = v end
			copy[KILL_TOP_GUN] = true
			streakWeapons = copy
		end
	end
