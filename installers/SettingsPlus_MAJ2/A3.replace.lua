	-- [SettingsPlus v2] plus de choix d'atmosphère : celle du jour (défaut) pour tous les ciels, celle de la nuit pour « Night »
	appliers.SettingSky = function()
		local sky = get("SettingSky")
		pcall(XS.Extras.apply, sky, (sky == "night") and "night" or "day")
	end
