			* (1 + (cfg.LiveFeel.Assist.CloseBoost or 0.25) * bestCl) * dt * 60
			* Snap.TrackFall(bestRange))   -- [AimAssist167] plus c'est loin, moins ça suit