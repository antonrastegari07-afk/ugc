		local busy = Extra.aimBusy()
		-- [Fixes145] 🔭 PC, 3e personne LIBRE : arme à lunette → on passe en 1re personne le temps de viser
		if Extra.freeScope then
			Extra.freeScope((held.mouse or held.key or held.pad) and alive and not busy
				and not WeaponSharedState.AreActionsBlocked() or false)
		end
