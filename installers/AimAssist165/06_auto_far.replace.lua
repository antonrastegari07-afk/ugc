							-- [AimAssist165] de loin, il faut être un peu plus près du corps (au plus -25 % au-delà de 300 studs)
							local sp0, _, inf0 = Snap.GetTarget()
							hasTarget = sp0 ~= nil
							if hasTarget and inf0 and inf0.d and inf0.allowed then
								local far = math.clamp(((inf0.dist or 0) - 100) / 200, 0, 1)
								hasTarget = inf0.d <= inf0.allowed * (1 - (cfg.LiveFeel.Assist.AutoFarShrink or 0.25) * far)
							end