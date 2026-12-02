			-- 🛡️ [PtsSafe v1] copie de secours (quota MemoryStore séparé) : à la fermeture de TOUS les
			--    serveurs, les DataStores saturent → les sauvegardes ratées sont rattrapées au retour.
			if _G.PtsSafe then _G.PtsSafe.stash(userId, data.points, "shutdown") end
			pcall(function()
				SESSION_LOCK_STORE:SetAsync("lock_" .. userId, {
					points = data.points,
