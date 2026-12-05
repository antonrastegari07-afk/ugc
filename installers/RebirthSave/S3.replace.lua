	-- 🔄 [RebirthSave v1] Parti PENDANT la sauvegarde (≈ 1 s) : le rebirth n'a pas pu être
	--    appliqué → on le REND (compteur du jour remis comme avant). Jamais dépensé pour rien.
	if not player.Parent then
		pcall(function()
			rebirthCountDailyStore:UpdateAsync("DailyRebirthCount_" .. userId, function(old)
				if type(old) ~= "table" or old.lastRebirthAt ~= now then return nil end
				old.count         = math.max(0, (old.count or 1) - 1)
				old.lastRebirthAt = prevLast
				old.resetAt       = prevReset
				return old
			end)
		end)
		invalidateCache(userId)
		processing[userId] = nil
		print("[REBIRTH] Rendu (joueur parti avant l'application): " .. player.Name)
		return
	end

	-- Autoriser dans le script principal
