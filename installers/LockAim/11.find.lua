				if AimAlpha > 0.001 then
					total = total * (1 - AimAlpha) + (DS.ADS or 0) * AimAlpha
