	if loaded and directReady then
		moveCharacter(character, directCp)
		local directNum = getCheckpointNumber(savedName)
		if directNum then
			updateLeaderboard(player, directNum)
		end
		return
	end
