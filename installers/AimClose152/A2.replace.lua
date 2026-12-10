						local d = (Vector2.new(sp.X, sp.Y) - cursor).Magnitude
						-- [AimClose152] de près (mobile) : distance mesurée depuis le BORD de la pièce et rayon
						--   un peu plus large (max +25 %). La correction reste la même (pas plus forte).
						local cl = Snap.Close(dist)
						if cl > 0 then
							d = math.max(0, d - cl * Snap.HalfPx(part, sp.Z))
							allowed *= 1 + (cfg.LiveFeel.Assist.CloseBoost or 0.25) * cl
						end
						local score = byNear and dist or d
						if d < allowed and score < bestScore then
