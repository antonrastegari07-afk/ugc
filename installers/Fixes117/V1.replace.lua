	W = W * (1 + math.min(dist, 300) / 300 * ((T.FarWidthBoost or 2.5) - 1))
	-- [Fixes117] 📏 TAILLE MAX : la largeur ne dépasse jamais MaxWidth (avant : jusqu'à ×2,5 au loin)
	W = math.min(W, T.MaxWidth or VFX.Config.RivalsMaxWidth or 1.6)
