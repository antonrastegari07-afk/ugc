		MyMouse     = mouse
		-- [NewGunsAnim v1] arme animée ? (Extra.GA reste nil pour toutes tes autres armes)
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
			end
		end
