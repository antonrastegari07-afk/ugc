	local userId = player.UserId
	if flameData[userId] then
		-- [StreakUI v7] retour sur le MÊME serveur en moins de 20 s : les données sont encore en mémoire,
		-- mais le nouveau joueur ne recevait jamais sa streak → « loading… » à l'infini. On la renvoie.
		if not pcall(flameProcessLogin, player) then pcall(flamePushAttribs, player, flameData[userId]) end
		syncToClient(player)
		if _G.StreakPermSync then task.defer(_G.StreakPermSync, player) end
		return
	end

	local ok, rec = flameLoadMem(userId)
