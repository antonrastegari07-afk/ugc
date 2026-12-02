				camera.CFrame = CFrame.new(camPos, lookAt) * CFrame.Angles(0, 0, WeaponSharedState.GetCameraRoll())
				if Extra.lockAimFade then Extra.lockAimFade(camPos, la) end   -- 🎯 [LockAim v1]
