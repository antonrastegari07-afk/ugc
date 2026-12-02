				local charPos = rp.Position + Vector3.new(0, CameraHeight, 0)
				local lookAt = charPos + rot.RightVector * CameraSideOffset
				local desired = lookAt - rot.LookVector * CameraDistance + Vector3.new(0, CameraVerticalLift, 0)
