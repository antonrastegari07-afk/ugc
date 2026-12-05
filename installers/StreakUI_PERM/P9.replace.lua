		if reward.type == "perm" and _G.StreakPermSync then task.defer(_G.StreakPermSync, player) end   -- [StreakUI v2]
		print(string.format("[Streak] %s a réclamé jour %d (%s)", player.Name, day, reward.type))
