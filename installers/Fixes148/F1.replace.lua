				-- [Fixes148] l'œil RESTE dans la lunette tant qu'elle est encore visible (sortie) : avant, la caméra
				--   revenait à l'épaule pendant que la lunette s'effaçait → on voyait son perso dedans.
				local eye = cfg.ADS.Scope and Extra.lockAimCfg().ScopeOverlay ~= false
					and (Extra.lockAimOn or (Extra.scopeEyeOn == true and ScopeAlpha > 0.02))
				if eye then
					-- [Fixes148] MÊME direction que la vue épaule qu'on vient de calculer (avant : l'angle brut,
					--   sans la légère plongée de la vue épaule → la vue partait vers le haut en visant)
					camera.CFrame = CFrame.new(rp.Position + Vector3.new(0, 1.5, 0) + (MyHumanoid.CameraOffset or Vector3.zero))
						* camera.CFrame.Rotation
