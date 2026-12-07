	syncToClient(player)
	if _G.StreakPermSync then task.defer(_G.StreakPermSync, player) end   -- [StreakUI v2] objets permanents
	pruneExpiredTools(userId)
	-- [Fixes120] 🔥 arrivé DIRECTEMENT en PvP (changement de serveur) : l'arène a donné les armes AVANT
	--   que la streak soit chargée → on les redonne maintenant, armes de streak comprises.
	--   (2 vérifications : tout de suite et 3 s plus tard, si l'entrée en arène était en cours)
	task.spawn(function()
		for _, delay in ipairs({ 0.5, 3 }) do
			task.wait(delay)
			if not player.Parent then return end
			local pa = _G.PlayersInArena
			if type(pa) == "table" and pa[userId] and _G.ArenaRegiveGuns and _G.GetStreakTempWeapons then
				local ok, set = pcall(_G.GetStreakTempWeapons, userId)
				if ok and type(set) == "table" and next(set) ~= nil then
					-- déjà toutes là ? (rien à faire)
					local missing = false
					for name in pairs(set) do
						local has = false
						for _, h in ipairs({ player:FindFirstChildOfClass("Backpack"), player.Character }) do
							if h and h:FindFirstChild(name) then has = true end
						end
						if not has then missing = true; break end
					end
					if missing then _G.ArenaRegiveGuns(userId) end
					return
				end
			end
		end
	end)
