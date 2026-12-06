		SetAiming(false) -- garde Extra.aimInput pour reprendre après le geste
		if Extra.GA then pcall(Extra.GA.reload, AmmoInClip == 0) end   -- [NewGunsAnim v2] rechargement animé
