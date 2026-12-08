			elseif input == FireTouchInput and FireTouchLastPos then
				local np = Vector2.new(input.Position.X, input.Position.Y)
				local d = np - FireTouchLastPos; FireTouchLastPos = np
				CameraYaw -= d.X * FireDragSensitivity * hipMult
				CameraPitch = math.clamp(CameraPitch - d.Y * FireDragSensitivity * hipMult, PitchMin, PitchMax)
			elseif input == Extra.aimDragInput and Extra.aimDragLast then   -- [Fixes144] doigt sur le bouton de visée (lunette)
				local np = Vector2.new(input.Position.X, input.Position.Y)
				local d = np - Extra.aimDragLast; Extra.aimDragLast = np
				CameraYaw -= d.X * FireDragSensitivity * hipMult
				CameraPitch = math.clamp(CameraPitch - d.Y * FireDragSensitivity * hipMult, PitchMin, PitchMax)
