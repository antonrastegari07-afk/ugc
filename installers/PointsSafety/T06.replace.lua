		local pts = validatePoints(unifiedData.points)
		-- 🛡️ [PtsSafe v1] copie de secours plus RÉCENTE que cette sauvegarde ? (achat Robux / départ /
		--    fermeture de serveur dont la sauvegarde a échoué) → c'est elle la bonne valeur.
		if _G.PtsSafe then
			local alt = _G.PtsSafe.newerThan(userId, unifiedData.lastSavedAt, pts)
			if alt then pts = validatePoints(alt) end
		end
