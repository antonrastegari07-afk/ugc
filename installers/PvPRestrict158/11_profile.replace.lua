	-- [PvPRestrict158] 11) ⚔️ restrictions PvP : état, palier effectif (-1 par semaine calme), historique
	task.spawn(function()
		if _G.PvPRestrict and type(_G.PvPRestrict.Profile) == "function" then
			local ok, r = pcall(_G.PvPRestrict.Profile, userId)
			if ok and type(r) == "table" then profile.pvpRestrict = r end
		end
		decrement()
	end)

	-- Attendre toutes les lectures (max 8s)
