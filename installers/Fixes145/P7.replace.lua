		-- [Fixes145] dans la lunette : pas d'aide qui dévie la balle, elle part sur la croix
		local inScope = cfg.ADS.Scope and ScopeAlpha > 0.5
		if not inScope and not Snap.PreservesHit(detectOrigin, detectDir) then snapPos, snapF = Snap.GetTarget() end
