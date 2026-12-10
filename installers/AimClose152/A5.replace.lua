			bestDist, bestPos = d, sp2
			bestLim, bestCenter, bestCl = lim, dc, cl   -- [AimClose152]
		end
		if not bestPos or bestCenter < A.Deadzone then return end
		local delta = bestPos - center
		local radPerPixel = math.rad(camera.FieldOfView) / vp.Y
		-- [AimClose152] force ×(1 + 0.25 × proximité) de près seulement (de loin : ×1, inchangé)
		local pull = math.min(1, A.Strength * cfg.LiveFeel.Assist.TrackingStrength * (1 - bestDist/bestLim)
			* (1 + (cfg.LiveFeel.Assist.CloseBoost or 0.25) * bestCl) * dt * 60)
