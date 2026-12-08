		-- [Fixes143] pas en mode lock (lunette de la visée épaule) : la caméra lock garde la souris
		if cfg.ADS.Scope and ScopeAlpha > 0.02 and not WeaponSharedState.IsThirdPersonLock() then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
