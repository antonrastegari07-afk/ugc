		local function stopBurst()
			return not Extra.holdFire()
				or not (LeftButtonDown or AutoShooting)
				or AmmoInClip <= 0 or Reloading or Extra.wallStop()   -- [Combat C6d]
				or not MyHumanoid or MyHumanoid.Health <= 0
		end
		repeat
			fireOneVolley()
			NextAllowedShot = os.clock() + cfg.FireRate   -- 🆕 verrouille jusqu'au prochain tir autorisé
			if stopBurst() then break end
			nextShot += cfg.FireRate
			if nextShot < os.clock() - cfg.FireRate then nextShot = os.clock() end
			-- on sort de l'attente dès que le bouton est relâché
			repeat RunService.Heartbeat:Wait()
			until os.clock() >= nextShot or not (LeftButtonDown or AutoShooting)
			if stopBurst() then break end   -- 🩹 relâché pendant l'attente → pas de 2e coup
		until false
