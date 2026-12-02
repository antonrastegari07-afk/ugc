		-- 🎯 [LockAim v1] visible aussi en mode lock (visée épaule)
		b.Visible = IsActuallyFirstPerson() or WeaponSharedState.IsThirdPersonLock()
		local state = (Aiming or Extra.lockAimOn) and "active" or (Extra.aimInput.mobile and "pending" or "off")
