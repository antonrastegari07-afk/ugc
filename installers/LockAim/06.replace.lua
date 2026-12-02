		if not IsActuallyFirstPerson() and not WeaponSharedState.IsThirdPersonLock() then   -- 🎯 [LockAim v1]
			Extra.requestAim("mobile", false)
