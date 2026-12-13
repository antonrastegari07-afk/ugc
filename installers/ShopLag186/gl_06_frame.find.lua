	build()

	-- [GlowFix v1] reconstruction seulement sur un vrai changement d'écran (pas le clavier du chat)
	watchViewport(build, function() return frame.Parent ~= nil end)
end
