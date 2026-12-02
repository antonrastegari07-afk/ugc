		-- ✅ Lecture réussie : les écritures sont maintenant autorisées pour ce joueur
		progressLoaded[userId] = true
		-- 🛡️ [CPFix v1] aucune progression en base → rien à protéger
		if loadedName == nil then CPFix.confirmed[userId] = true end
