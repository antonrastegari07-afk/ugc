	-- [ShopLag186] avant : construit tout de suite, même dans un shop fermé (≈ 250 à 350 éléments par glow).
	-- Maintenant : tout de suite seulement s'il est déjà à l'écran (ou hors PlayerGui), sinon à la 1re ouverture.
	if not inPG186 or isReallyShown(imageLabel) then buildGlow() end

	if CONFIG.responsive then
		-- [GlowFix v1] reconstruction seulement sur un vrai changement d'écran (pas le clavier du chat)
		watchViewport(refresh186, function() return imageLabel.Parent ~= nil end) -- [ShopLag186] refresh186 au lieu de buildGlow
	end
end
