				-- 🎯 [LockAim v1] visée épaule : même vue, la caméra se rapproche (angle conservé)
				local la = Extra.lockAimStep and Extra.lockAimStep(dt) or 0
				local camDist, camSide, camLift = CameraDistance, CameraSideOffset, CameraVerticalLift
				if la > 0 then
					local LA = Extra.lockAimCfg()
					camDist = CameraDistance + ((LA.Distance or CameraDistance) - CameraDistance) * la
					camSide = CameraSideOffset + ((LA.Side or CameraSideOffset) - CameraSideOffset) * la
					camLift = LA.Lift and (CameraVerticalLift + (LA.Lift - CameraVerticalLift) * la)
						or CameraVerticalLift * (camDist / CameraDistance)
				end
				local charPos = rp.Position + Vector3.new(0, CameraHeight, 0)
				local lookAt = charPos + rot.RightVector * camSide
				local desired = lookAt - rot.LookVector * camDist + Vector3.new(0, camLift, 0)
