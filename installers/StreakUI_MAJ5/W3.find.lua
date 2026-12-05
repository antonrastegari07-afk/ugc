	local userId = player.UserId
	if flameData[userId] then return end

	local ok, rec = flameLoadMem(userId)
