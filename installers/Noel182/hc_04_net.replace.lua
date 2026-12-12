		cancelArmed = cancel
		task.delay((B.SlamDelay or 0.8) / 1.35 + 0.15, function() reached = true end)   -- [N182] filet si l'animation n'a pas de repère « Slam »
