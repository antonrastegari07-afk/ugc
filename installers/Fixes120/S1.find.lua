	syncToClient(player)
	if _G.StreakPermSync then task.defer(_G.StreakPermSync, player) end   -- [StreakUI v2] objets permanents
	pruneExpiredTools(userId)
