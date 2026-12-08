		if SavedMouseIconEnabled ~= nil then
			UserInputService.MouseIconEnabled = SavedMouseIconEnabled; SavedMouseIconEnabled = nil
		end
		-- même logique : pas de dé-lock souris en 1re personne (switch d'arme)
		if (WeaponSharedState.IsThirdPersonLock() or IsMobile)
			and not (Extra and Extra.otherOwnsCam and Extra.otherOwnsCam()) then
