	local maxHold = strictFloor and STRICT_HOLD or MAX_HOLD   -- [ReloadSafe152]
	while myId == holdId and hrp.Parent and os.clock() - t0 < maxHold do
		task.wait(0.05)
		if isAreaLoaded(targetCF.Position, strictFloor) then break end