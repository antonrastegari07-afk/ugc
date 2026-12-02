				local okW, err = pcall(function()
					-- 🛡️ [DSGuard v1] budget tombé pendant le lot → on saute (réserve gardée pour les sauvegardes)
					local okB, bud = pcall(function() return DataStoreService:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.GetAsync) end)
					if okB and bud < 40 then return end
					local data = load(uid, 30)
