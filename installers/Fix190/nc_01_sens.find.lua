	local alKey = tostring(player.UserId) .. (isJoined and "j" or "l")
	local alNow = os.clock()
	if alLastNotif[alKey] and alNow - alLastNotif[alKey] < 2 then return end
	alLastNotif[alKey] = alNow
