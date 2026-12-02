			-- Téléporter (🛡️ [CPFix v1] checkpoint introuvable → le plus proche en dessous ; TP vérifié)
			local checkpoint = CPFix.resolve(savedName)
			if checkpoint then
				CPFix.moveAndConfirm(player, character, checkpoint)
