	while player.Parent and prod.kind == "skip" and not pointsReady(uid) and os.clock() - tw < 90 do task.wait(0.5) end   -- [Noel180] un Skip attend aussi les points
	if applyProduct(player, prod, tostring(info.PurchaseId), false) then return GRANTED end
