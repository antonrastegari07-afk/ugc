	-- [ReloadSafe152] sol réel trouvé → téléport « sol obligatoire » (le client attend le sol, 4 s max)
	local cf, hasFloor = floorTarget(character, targetPart)
	return safeTeleport(character, cf, hasFloor == true)