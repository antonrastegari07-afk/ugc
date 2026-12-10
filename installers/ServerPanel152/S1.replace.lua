	local now = os.clock()
	if joinDebounce[player.UserId] and now - joinDebounce[player.UserId] < JOIN_COOLDOWN then
		joinFailedEvent:FireClient(player, "wait")   -- [ServerPanel152] avant : rien → bouton bloqué 15 s
		return
	end
