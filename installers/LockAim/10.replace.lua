				local targetFOV = Aiming and aimFOV or cfg.ADS.HipFOV
				-- 🎯 [LockAim v1] zoom de la visée épaule (attribut d'arme « LockAimFOV » prioritaire)
				if not Aiming and Extra.lockAimOn then
					local LA = Extra.lockAimCfg()
					targetFOV = tool:GetAttribute("LockAimFOV") or (scope and LA.ScopeFOV) or LA.FOV or targetFOV
					fovSpeed = LA.Speed or fovSpeed
				end
