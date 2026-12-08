				local d = np - Extra.aimDragLast; Extra.aimDragLast = np
				CameraYaw -= d.X * FireDragSensitivity * hipMult
				CameraPitch = math.clamp(CameraPitch - d.Y * FireDragSensitivity * hipMult, PitchMin, PitchMax)
			elseif Extra.btnLook and Extra.btnLook[input] then   -- [Fixes151] doigt parti d'un bouton de jeu
				local L = Extra.btnLook[input]
				local np = Vector2.new(input.Position.X, input.Position.Y)
				if not L.on then
					-- simple appui (petit tremblement du doigt) : la vue ne bouge pas
					if (np - L.start).Magnitude < 12 then return end
					L.on = true; L.last = np   -- la vue part d'ici : aucun saut
					return
				end
				local d = np - L.last; L.last = np
				if RightDragInput then return end   -- un autre doigt tourne déjà la vue : pas de double rotation
				CameraYaw -= d.X * FireDragSensitivity * hipMult
				CameraPitch = math.clamp(CameraPitch - d.Y * FireDragSensitivity * hipMult, PitchMin, PitchMax)
			end
