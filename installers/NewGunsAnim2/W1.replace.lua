		-- [NewGunsAnim v2] 🔫 RAFALE (FireMode = "Burst") : un clic = BurstCount coups, même si on relâche
		--    le bouton ; puis une petite pause (BurstDelay) avant la rafale suivante.
		local burstLeft = (cfg.FireMode == "Burst") and math.max(1, math.floor(cfg.BurstCount or 3)) or nil
		local function stopBurst()
			if burstLeft then
				return burstLeft <= 0 or AmmoInClip <= 0 or Reloading or Extra.wallStop()
					or not MyHumanoid or MyHumanoid.Health <= 0 or tool.Parent ~= MyCharacter
			end
			return not Extra.holdFire()
				or not (LeftButtonDown or AutoShooting)
				or AmmoInClip <= 0 or Reloading or Extra.wallStop()   -- [Combat C6d]
				or not MyHumanoid or MyHumanoid.Health <= 0
		end
		repeat
			fireOneVolley()
			NextAllowedShot = os.clock() + cfg.FireRate   -- 🆕 verrouille jusqu'au prochain tir autorisé
			if burstLeft then
				burstLeft -= 1
				if burstLeft <= 0 then NextAllowedShot = os.clock() + math.max(cfg.FireRate, cfg.BurstDelay or 0.3) end
			end
			if stopBurst() then break end
			nextShot += cfg.FireRate
			if nextShot < os.clock() - cfg.FireRate then nextShot = os.clock() end
			-- on sort de l'attente dès que le bouton est relâché (sauf pendant une rafale)
			repeat RunService.Heartbeat:Wait()
			until os.clock() >= nextShot or (not burstLeft and not (LeftButtonDown or AutoShooting))
			if stopBurst() then break end   -- 🩹 relâché pendant l'attente → pas de 2e coup
		until false
