		-- 🛡️ [PtsSafe v1] même garde anti-chute que les sauvegardes normales (avant : aucune garde ici,
		--    une valeur anormale bloquée pendant la partie était écrite à la fermeture du serveur)
		if total >= 0 and total <= 1000000000000 and LossGuard.validateSave(userId, total, "BindToClose") then
