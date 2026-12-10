			local sp2 = Vector2.new(sp.X, sp.Y)
			local d = (sp2 - center).Magnitude
			-- [AimClose152] 📱 de près : mesuré depuis le BORD du torse + rayon un peu plus large (max +25 %).
			--   De loin (cl = 0) : exactement le même calcul qu'avant.
			local dc = d
			local cl = Snap.Close((wp - camera.CFrame.Position).Magnitude)
			local lim = radius
			if cl > 0 then
				d = math.max(0, d - cl * Snap.HalfPx(torso, sp.Z))
				lim = radius * (1 + (cfg.LiveFeel.Assist.CloseBoost or 0.25) * cl)
			end
			if d >= lim or d >= bestDist then continue end
