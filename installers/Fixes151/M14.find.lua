				local d = np - Extra.aimDragLast; Extra.aimDragLast = np
				CameraYaw -= d.X * FireDragSensitivity * hipMult
				CameraPitch = math.clamp(CameraPitch - d.Y * FireDragSensitivity * hipMult, PitchMin, PitchMax)
			end
