	while myId == holdId and hrp.Parent and os.clock() - t0 < MAX_HOLD do
		task.wait(0.05)
		if isAreaLoaded(targetCF.Position) then break end