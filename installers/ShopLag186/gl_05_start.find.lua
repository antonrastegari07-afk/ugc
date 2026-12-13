	buildGlow()

	if CONFIG.responsive then
		-- [GlowFix v1] reconstruction seulement sur un vrai changement d'écran (pas le clavier du chat)
		watchViewport(buildGlow, function() return imageLabel.Parent ~= nil end)
	end
end
