	if not tr and inAir then task.delay((B.SlamDelay or 0.8) / 1.35, slam) end
	task.delay((B.SlamDelay or 0.8) + 0.9, slam)        -- filet de sécurité (chute très longue, plafond, etc.)
