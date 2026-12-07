		for id in pairs(ghosts) do placeGhost(id) end
		for k, v in pairs(LOOK_DEF) do wl[k] = v end   -- [Fixes136] look par défaut aussi
		refreshLook()
		paintSelection()
	end)
