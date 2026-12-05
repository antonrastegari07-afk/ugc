	flameProcessLogin(player)  -- met à jour streak + save + attribs
	syncToClient(player)
	if _G.StreakPermSync then task.defer(_G.StreakPermSync, player) end   -- [StreakUI v2] objets permanents
