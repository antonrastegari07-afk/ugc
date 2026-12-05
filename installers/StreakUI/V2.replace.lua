	player:SetAttribute("FlameCanRecover", rec.recoverDeadline ~= nil and rec.recoverDeadline > os.time())
	-- [StreakUI v1] ancienne streak affichée sur la carte « streak perdue » (avant : un mauvais nombre)
	player:SetAttribute("FlameLostStreak",
		(rec.recoverDeadline ~= nil and rec.recoverDeadline > os.time()) and (rec.prevStreak or 0) or nil)
