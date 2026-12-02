				-- 🎯 [LockAim v1] la visée épaule suit la MÊME règle que la visée des autres vues
				local aimA = math.max(AimAlpha, Extra.lockAimAlpha or 0)
				if aimA > 0.001 then
					total = total * (1 - aimA) + (DS.ADS or 0) * aimA
