		-- [AimAssist166] dans la lunette : même aide que hors visée (même cercle à l'écran, pas agrandi)
		if not Snap.PreservesHit(detectOrigin, detectDir) then snapPos, snapF = Snap.GetTarget() end