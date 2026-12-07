				-- [Fixes121] fenêtre ouverte : la souris sert au menu, pas à la caméra
				if input.UserInputType == Enum.UserInputType.MouseMovement and not WeaponSharedState.UIMouseBlocked() then
					CameraYaw -= input.Delta.X * PCMobileSensitivity * hipMult
