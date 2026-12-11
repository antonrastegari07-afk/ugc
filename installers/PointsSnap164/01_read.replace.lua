	-- [PointsSnap164] 12) 📸 historique des points (1 photo par jour de connexion, gardée 1 mois)
	pendingReads = pendingReads + 1
	task.spawn(function()
		if _G.PointsSnap and type(_G.PointsSnap.Profile) == "function" then
			local ok, r = pcall(_G.PointsSnap.Profile, userId)
			if ok and type(r) == "table" then profile.pointsSnap = r end
		end
		decrement()
	end)

	-- Attendre toutes les lectures (max 8s)
