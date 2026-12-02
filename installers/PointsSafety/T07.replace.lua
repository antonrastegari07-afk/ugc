	-- 🛡️ [PtsSafe v1] AUCUNE fiche dans PlayerData_v2. Avant les très vieux stores (qui pouvaient
	--    renvoyer 0 = « nouveau joueur »), on cherche une trace fiable de ses points :
	--    copie de secours → ancienne fiche PlayerData_v1 → TopPoints_v1.
	if _G.PtsSafe then
		local rec, failed = _G.PtsSafe.recoverMissing(userId)
		if failed then
			_G.PlayerDataStats.loadFail = _G.PlayerDataStats.loadFail + 1
			warn(string.format("🚨 [PtsSafe] vérification impossible pour %d (lecture en échec) → nouvel essai, jamais de 0 par défaut", userId))
			return nil
		end
		if rec then
			if playerRedeemedCodes[userId] == nil then playerRedeemedCodes[userId] = {} end
			warn(string.format("🚑 [PtsSafe] fiche PlayerData_v2 absente pour %d → %d pts retrouvés", userId, rec))
			return validatePoints(rec)
		end
	end
	-- 3. ✅ MIGRATION : pas trouvé dans unifié, lire ancien store (points + rebirths uniquement)
