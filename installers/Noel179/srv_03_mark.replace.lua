	lastBounce[player.UserId] = os.clock()
	if not grounded(player.Character) then airUsed[player.UserId] = true watchAir() end   -- [Noel179] rebond en l'air utilisé
