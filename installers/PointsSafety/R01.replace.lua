		-- 🛡️ [PtsSafe v1] points PAYÉS en Robux : copie de secours AVANT de répondre « accordé » à
		--    Roblox. Si la sauvegarde normale échoue ensuite (DataStore saturé, serveur qui ferme,
		--    joueur qui part), les points sont retrouvés au prochain chargement.
		if _G.PtsSafe then
			pcall(_G.PtsSafe.stash, userId, d.tempsJoueurs[userId].base + d.tempsJoueurs[userId].future, "purchase")
		end
		task.spawn(function()
			local totalPoints = d.tempsJoueurs[userId].base + d.tempsJoueurs[userId].future
			pcall(function() d.secureSave(userId, totalPoints) end)
		end)
