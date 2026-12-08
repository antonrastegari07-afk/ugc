					targetFOV = tool:GetAttribute("LockAimFOV")
						or (scope and (LA.ScopeOverlay ~= false and cfg.ADS.ScopeFOV or LA.ScopeFOV))   -- [Fixes143]
						or LA.FOV or targetFOV
