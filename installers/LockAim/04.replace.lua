	-- ════════════════════════════════════════════════════════════════════
	-- 🎯 [LockAim v1] VISÉE ÉPAULE EN MODE LOCK (style GTA)
	--   Même vue que le mode lock, la caméra se rapproche de l'épaule + léger zoom.
	--   • même direction de visée : le viseur reste sur la même cible pendant le zoom
	--   • sensibilité = ta « Aim Sensitivity » (exactement comme la visée 1re personne)
	--   • dispersion = mêmes règles que la visée des autres vues
	--   • accessoires de TON perso qui gênent la vue → semi-transparents (chez toi seulement)
	--   Réglages par arme possibles : cfg.ADS.LockAim = { Distance=…, FOV=… } ou attribut
	--   « LockAimFOV » sur le Tool. Coupure en direct : workspace:SetAttribute("WeaponLockAim", false)
	-- ════════════════════════════════════════════════════════════════════
	Extra.LA = {
		Enabled  = true,
		Distance = 6.5,    -- distance caméra en visée (11 au repos)
		Side     = 2.6,    -- décalage épaule en visée (3.5 au repos)
		Lift     = nil,    -- nil = proportionnel → l'angle de vue ne bouge pas pendant le zoom
		FOV      = 55,     -- FOV en visée (70 au repos)
		ScopeFOV = 40,     -- armes à lunette (sniper)
		Speed    = 12,     -- vitesse d'entrée / sortie (comme l'ADS)
		Fade     = 0.6,    -- transparence des accessoires dans le chemin (0 = désactivé)
		FadeDist = 14,     -- studs devant la caméra où on cherche ce qui gêne
	}
	Extra.lockAimOn, Extra.lockAimAlpha, Extra.lockAimWant = false, 0, false
	Extra.lockAimCfg = function()
		local o = cfg.ADS and cfg.ADS.LockAim
		if type(o) ~= "table" then return Extra.LA end
		if not Extra.LAmerged then
			local m = table.clone(Extra.LA)
			for k, v in pairs(o) do m[k] = v end
			Extra.LAmerged = m
		end
		return Extra.LAmerged
	end
	Extra.lockAimAllowed = function()
		local LA = Extra.lockAimCfg()
		if LA.Enabled == false or not cfg.ADS.Enabled then return false end
		if workspace:GetAttribute("WeaponLockAim") == false then return false end
		if not WeaponSharedState.IsThirdPersonLock() or IsActuallyFirstPerson() then return false end
		if not MyCharacter or MyCharacter ~= Players.LocalPlayer.Character or tool.Parent ~= MyCharacter then return false end
		if not MyHumanoid or MyHumanoid.Health <= 0 then return false end
		if Extra.aimBusy() or WeaponSharedState.AreActionsBlocked() then return false end
		return true
	end
	-- Appelée à chaque image par la caméra lock. Renvoie 0 (repos) → 1 (visée).
	Extra.lockAimStep = function(dt)
		local want = Extra.lockAimWant and Extra.lockAimAllowed() or false
		if want ~= Extra.lockAimOn then
			Extra.lockAimOn = want
			if not Aiming then WeaponSharedState.SetAiming(want) end   -- pause du sprint, comme l'ADS
			if Extra.refreshMobileAim then Extra.refreshMobileAim() end
		end
		local target = want and 1 or 0
		local speed = Extra.lockAimCfg().Speed or 12
		local a = Extra.lockAimAlpha + (target - Extra.lockAimAlpha) * math.clamp(dt * speed, 0, 1)
		if math.abs(a - target) < 0.002 then a = target end
		Extra.lockAimAlpha = a
		return a
	end
	-- PC : exactement la même valeur que la visée 1re personne
	Extra.lockAimSens = function()
		local aimSens = GetSetting("SettingAimSensitivity", nil)
		return aimSens and math.clamp(aimSens / 100, 0.1, 1) or cfg.ADS.SensitivityScale
	end
	-- Accessoires / tête de MON perso entre la caméra et le viseur → semi-transparents.
	-- LocalTransparencyModifier = local : les autres joueurs ne voient aucun changement.
	Extra.lockAimFade = function(camPos, alpha)
		local faded = Extra.lockAimFaded
		local amount = (Extra.lockAimCfg().Fade or 0) * (alpha or 0)
		if amount <= 0.01 or not camPos or not MyCharacter then
			if faded then
				for p, v in pairs(faded) do
					-- on ne remet à 0 que si personne d'autre n'a changé la valeur entre-temps
					if p.Parent and math.abs(p.LocalTransparencyModifier - v) < 0.01 then
						p.LocalTransparencyModifier = 0
					end
				end
				Extra.lockAimFaded = nil
			end
			return
		end
		local now = os.clock()
		local list = Extra.lockAimParts
		if not list or Extra.lockAimPartsOf ~= MyCharacter or now - (Extra.lockAimPartsAt or 0) > 2 then
			list = {}
			for _, d in ipairs(MyCharacter:GetDescendants()) do
				if d:IsA("BasePart") and (d.Name == "Head" or d:FindFirstAncestorOfClass("Accessory")) then
					table.insert(list, d)
				end
			end
			Extra.lockAimParts, Extra.lockAimPartsOf, Extra.lockAimPartsAt = list, MyCharacter, now
		end
		faded = faded or {}
		Extra.lockAimFaded = faded
		local look = camera.CFrame.LookVector
		local reach = Extra.lockAimCfg().FadeDist or 14
		for _, p in ipairs(list) do
			if p.Parent then
				local rel = p.Position - camPos
				local along = rel:Dot(look)
				local inPath = false
				if along > -1 and along < reach then
					local perp = (rel - look * along).Magnitude
					inPath = perp < (p.Size.Magnitude * 0.5 + 0.4 + math.max(along, 0) * 0.1)
				end
				if inPath then
					p.LocalTransparencyModifier = amount
					faded[p] = amount
				elseif faded[p] then
					if math.abs(p.LocalTransparencyModifier - faded[p]) < 0.01 then
						p.LocalTransparencyModifier = 0
					end
					faded[p] = nil
				end
			end
		end
	end
	Extra.lockAimReset = function()
		Extra.lockAimWant = false
		if Extra.lockAimOn then
			Extra.lockAimOn = false
			if not Aiming then WeaponSharedState.SetAiming(false) end
		end
		Extra.lockAimAlpha = 0
		Extra.lockAimFade(nil, 0)
	end
	-- ADS tactile à bascule : pas besoin de tenir un deuxième doigt pendant le tir.
