			local id = need[idx]
			if not id then return end
			-- 🛡️ [DSGuard v1] budget DataStore bas : on saute (réserve gardée pour les sauvegardes des joueurs)
			local okB, bud = pcall(function() return DSS:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.GetAsync) end)
			if okB and bud < 40 then left -= 1 ; continue end
