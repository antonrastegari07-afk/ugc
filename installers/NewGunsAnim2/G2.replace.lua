		MyMouse     = mouse
		-- [NewGunsAnim v2] arme animée ? (Extra.GA reste nil pour toutes tes autres armes)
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
				-- l'arme est armée à chaque sortie : pas de tir / rechargement avant que la culasse soit relâchée
				local okR, ready = pcall(ga.readyTime)
				if okR and type(ready) == "number" and ready > 0 then
					Extra.cocking = true
					local tok = {}
					Extra.gaReadyTok = tok
					task.delay(ready, function()
						if Extra.gaReadyTok == tok then Extra.gaReadyTok = nil; Extra.cocking = false end
					end)
				end
			end
		end
