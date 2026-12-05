	if flameData[userId] then
		-- [StreakUI v7] le joueur n'a toujours pas sa streak (« loading… ») → on la renvoie
		if player:GetAttribute("FlameStreak") == nil then pcall(flamePushAttribs, player, flameData[userId]) end
		syncToClient(player)
	end
end)
