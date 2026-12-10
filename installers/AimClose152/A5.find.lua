			bestDist, bestPos = d, sp2
		end
		if not bestPos or bestDist < A.Deadzone then return end
		local delta = bestPos - center
		local radPerPixel = math.rad(camera.FieldOfView) / vp.Y
		local pull = math.min(1, A.Strength * cfg.LiveFeel.Assist.TrackingStrength * (1 - bestDist/radius) * dt * 60)
