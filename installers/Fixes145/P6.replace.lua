				if Extra.lockAimFade then Extra.lockAimFade(camPos, la) end   -- 🎯 [LockAim v1]
				-- [Fixes145] 🔭 lunette en visée épaule : la caméra passe à l'ŒIL (comme en 1re personne),
				--   le perso et l'arme sont cachés chez toi → on ne voit JAMAIS son perso dans la lunette,
				--   et la croix = l'axe exact du tir. On revient à l'épaule dès qu'on arrête de viser.
				local eye = cfg.ADS.Scope and Extra.lockAimOn and Extra.lockAimCfg().ScopeOverlay ~= false
				if eye then
					camera.CFrame = CFrame.new(rp.Position + Vector3.new(0, 1.5, 0) + (MyHumanoid.CameraOffset or Vector3.zero))
						* rot * CFrame.Angles(0, 0, WeaponSharedState.GetCameraRoll())
					SetWholeCharacterHidden(true)
				elseif Extra.scopeEyeOn then
					SetWholeCharacterHidden(false)
				end
				Extra.scopeEyeOn = eye
