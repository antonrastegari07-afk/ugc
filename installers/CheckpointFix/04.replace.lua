	if loaded and directReady then
		moveCharacter(character, directCp)
		local directNum = getCheckpointNumber(savedName)
		if directNum then
			updateLeaderboard(player, directNum)
		end
		-- 🛡️ [CPFix v1] position pas encore confirmée → on vérifie ce TP (et on le retente)
		if not CPFix.confirmed[userId] then
			spawnThreads[userId] = task.spawn(function()
				task.wait(0.4)
				if CPFix.isNear(character, directCp) then
					if player.Character == character then CPFix.confirmed[userId] = true end
				else
					CPFix.moveAndConfirm(player, character, directCp)
				end
				spawnThreads[userId] = nil
			end)
		end
		return
	end
