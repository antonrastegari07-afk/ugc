		AmmoInClip -= 1; UpdateAmmo(AmmoInClip)
		AutoshootHoldElapsed = 0
		Extra.scheduleBolt()   -- 🆕 verrou / levier après le coup
		if Extra.GA then pcall(Extra.GA.fire) end   -- [NewGunsAnim v2] animation de tir
