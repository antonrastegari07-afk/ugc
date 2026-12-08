		-- [Fixes151] une AUTRE arme est en main : on ne range que nos objets (souris, boutons des autres : intacts)
		local otherOn = Extra and Extra.otherActive and Extra.otherActive() or false
		if SavedMouseIconEnabled ~= nil then
			if not otherOn then UserInputService.MouseIconEnabled = SavedMouseIconEnabled end
			SavedMouseIconEnabled = nil
		end
		-- même logique : pas de dé-lock souris en 1re personne (switch d'arme)
		if not otherOn and (WeaponSharedState.IsThirdPersonLock() or IsMobile)
			and not (Extra and Extra.otherOwnsCam and Extra.otherOwnsCam()) then
