	-- 🛡️ [CPFix v1] progression chargée mais joueur pas encore replacé dessus
	if progressLoaded[userId] and not CPFix.confirmed[userId] and not skipNotify then
		local num = tonumber(string.match(checkpointName, "%d+"))
		local cur = playerCheckpoints[userId]
		if num and cur then
			if num < cur then
				local t = os.clock()
				if t - (CPFix.refusedLog[userId] or 0) > 30 then
					CPFix.refusedLog[userId] = t
					warn(string.format("🛡️ [CPFix] %s a touché Checkpoint%d mais sa progression est %d "
						.. "(position pas encore confirmée) → ignoré, sauvegarde protégée", player.Name, num, cur))
				end
				-- 🚑 on le ramène sur sa vraie progression (au plus 1 fois / 8 s)
				if t - (CPFix.rescueAt[userId] or 0) > 8 then
					CPFix.rescueAt[userId] = t
					local char = player.Character
					local target = CPFix.resolve and CPFix.resolve(sessionCheckpoints[userId])
					if char and target then
						task.spawn(CPFix.moveAndConfirm, player, char, target)
					end
				end
				return
			elseif not far then
				CPFix.confirmed[userId] = true   -- il est physiquement sur (ou après) sa progression
			end
		end
	end
	local current = sessionCheckpoints[userId]
	-- Éviter sauvegardes redondantes (sauf si c'est un skip)
