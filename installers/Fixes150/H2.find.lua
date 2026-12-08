				if eye then
					-- [Fixes148] MÊME direction que la vue épaule qu'on vient de calculer (avant : l'angle brut,
					--   sans la légère plongée de la vue épaule → la vue partait vers le haut en visant)
					camera.CFrame = CFrame.new(rp.Position + Vector3.new(0, 1.5, 0) + (MyHumanoid.CameraOffset or Vector3.zero))
						* camera.CFrame.Rotation
					SetWholeCharacterHidden(true)
