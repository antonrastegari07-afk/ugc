				if cfg.ADS.Scope and ScopeAlpha > 0.5 then
					-- [Fixes149] dans la lunette : le canon est SOUS l'œil → la traînée part du BAS de la lunette
					--   (chez toi seulement ; les autres joueurs la voient toujours partir de ton arme)
					local ccf = camera.CFrame
					local down = 2 * math.tan(math.rad(camera.FieldOfView / 2)) * 0.85
					SpawnLocalTracer(ccf.Position + ccf.LookVector * 2 - ccf.UpVector * down, endPos, nil)
				else
					SpawnLocalTracer(visualMuzzlePos, endPos, fpNow or Flash)   -- visuel depuis l'arme vue, accroché au canon
				end
