	-- mort → purge des GUIs d'arme restés à l'écran (boutons, curseur, HUD)
	-- [Perf152] 5 fois par seconde suffit (avant : toute la PlayerGui parcourue à CHAQUE image pendant la mort)
	if not alive and os.clock() - (cam:GetAttribute("WDWPurgeAt") or 0) > 0.2 then
		cam:SetAttribute("WDWPurgeAt", os.clock())
		purgeWeaponGuis()
	end