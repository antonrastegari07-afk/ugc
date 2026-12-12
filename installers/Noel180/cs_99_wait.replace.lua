	while player.Parent and not (settledOk(uid) and (prod.kind ~= "skip" or pointsReady(uid))) and os.clock() - tw < 90 do task.wait(0.5) end   -- [Noel180] attend aussi les points avant un Skip
