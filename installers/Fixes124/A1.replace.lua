				-- [Fixes124] 🎯 mobile / console / manette : le viseur disparaît aussi pendant la visée ADS
				--   (1re personne, on regarde dans le viseur de l'arme). Visée épaule (mode lock) : il reste.
				if (IsMobile or IS_CONSOLE or CI.IsGamepad()) and Aiming
					and tool:GetAttribute("KeepCursorWhileAiming") ~= true then
					hide = true
				end
				if not editing and not IsMobile then
					local wantSys = sysCur and not hide
