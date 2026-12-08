	storedWeapons[player.UserId] = nil
	announced[player] = nil
	updateDisplay(player)   -- [Fixes142] le joueur qui part ne compte plus
end)
