	local function ApplyAimAssist(dt)
		-- [AimAssist165] 📱🎮 mobile + manette : aide façon Fortnite (module AimAssistFN). Mesurée en ANGLE :
		--   identique dans la lunette. Module absent → l'ancienne aide mobile ci-dessous, inchangée.
		if Snap.AAGet() and (IsMobile or CI.IsGamepad()) and MyPlayer and MyCharacter then
			if not GetSetting("SettingAimAssist", true) or (IsMobile and not cfg.AimAssist.Enabled) then return end
			local dy, dp = Snap.AA.Step(dt, { vm = viewmodel, aiming = (Aiming or Extra.lockAimOn) == true,
				gamepad = not IsMobile, isEnemyPlayer = IsEnemyPlayer })
			if dy ~= 0 or dp ~= 0 then
				CameraYaw += dy
				CameraPitch = math.clamp(CameraPitch + dp, PitchMin, PitchMax)
			end
			return
		end
		local A = cfg.AimAssist
