					local sp, on = camera:WorldToViewportPoint(part.Position)
					if on and sp.Z > 0 then
						allowed = math.min(allowed, Snap.FarCapPx(sp.Z) * headScale)   -- [AimAssist166] de loin : pas plus gros que le perso
