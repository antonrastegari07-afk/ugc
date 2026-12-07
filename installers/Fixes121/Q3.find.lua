				if input.UserInputType == Enum.UserInputType.MouseMovement then
					CameraYaw -= input.Delta.X * PCMobileSensitivity * hipMult
