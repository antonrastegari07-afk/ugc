		MyMouse     = mouse
		-- [NewGunsAnim v3] arme animée ? (Extra.GA reste nil pour toutes tes autres armes)
		if Extra.GA then pcall(Extra.GA.unequipped) end
		Extra.GA = nil
		if NGA and tool:GetAttribute("GunAnimSet") then
			local okGA, ga = pcall(NGA.new, tool, {
				cfg = cfg,
				aiming = function() return Aiming end,
				lockAim = function() return Extra.lockAimOn end,
				ammo = function() return AmmoInClip end,
				reloading = function() return Reloading end,
				inspecting = function() return Extra.inspecting end,
				fp = IsActuallyFirstPerson,
			})
			if okGA and ga then
				Extra.GA = ga
				pcall(ga.equipped, MyCharacter, MyHumanoid)
				-- [NewGunsAnim v3] on peut tirer PENDANT la clanche de sortie : le tir coupe l'animation en douceur
			end
		end
