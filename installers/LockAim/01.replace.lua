		-- 🎯 [LockAim v1] en mode lock, le bouton ADS mobile sert à la visée épaule
		if IsMobile and not IsActuallyFirstPerson() and not WeaponSharedState.IsThirdPersonLock() then held.mobile = false end
