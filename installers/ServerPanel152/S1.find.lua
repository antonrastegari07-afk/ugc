	local now = os.clock()
	if joinDebounce[player.UserId] and now - joinDebounce[player.UserId] < JOIN_COOLDOWN then
		return
	end
