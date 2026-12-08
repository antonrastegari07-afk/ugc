				local eye = cfg.ADS.Scope and Extra.lockAimOn and Extra.lockAimCfg().ScopeOverlay ~= false
				if eye then
					camera.CFrame = CFrame.new(rp.Position + Vector3.new(0, 1.5, 0) + (MyHumanoid.CameraOffset or Vector3.zero))
						* rot * CFrame.Angles(0, 0, WeaponSharedState.GetCameraRoll())
