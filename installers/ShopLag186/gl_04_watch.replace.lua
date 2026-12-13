	stopWatching = watchVisibility(imageLabel, function(isShown)
		shown = isShown
		-- [ShopLag186] premier affichage (ou écran changé pendant qu'il était caché) : on construit maintenant.
		-- buildGlow() rend le glow visible et lance les animations puisque shown = true.
		if isShown and (not built or stale) then buildGlow() return end
