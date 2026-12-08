	-- [Fixes145] 🔭 LUNETTE EN 3e PERSONNE LIBRE (PC) : la caméra de Roblox passe en 1re personne
	--   (zoom bloqué au plus près) le temps de viser, puis revient EXACTEMENT au zoom d'avant.
	--   Le perso est caché par Roblox comme en 1re personne normale. Mobile / console : déjà gérés
	--   (1re personne et visée épaule).
	Extra.freeScope = function(want)
		if IsMobile or IS_CONSOLE or not cfg.ADS.Scope then return end
		local pl = MyPlayer; if not pl then return end
		local F = Extra.fs
		local function same(a, b) return math.abs(a - b) < 0.01 end
		if want and not F then
			if WeaponSharedState.IsThirdPersonLock() or IsActuallyFirstPerson() then return end
			if camera.CameraType ~= Enum.CameraType.Custom then return end
			F = { min = pl.CameraMinZoomDistance, max = pl.CameraMaxZoomDistance,
				dist = (camera.CFrame.Position - camera.Focus.Position).Magnitude }
			Extra.fs = F
			pl.CameraMinZoomDistance = 0.5; pl.CameraMaxZoomDistance = 0.5
			-- on vise dès que la caméra est arrivée à la tête (au plus 45 images, puis la connexion s'arrête)
			local n = 0
			F.conn = RunService.Heartbeat:Connect(function()
				n += 1
				if Extra.fs ~= F or IsActuallyFirstPerson() or n > 45 then
					if F.conn then F.conn:Disconnect(); F.conn = nil end
					if Extra.fs == F then Extra.updateAim() end
				end
			end)
		elseif not want and F then
			Extra.fs = nil
			if F.conn then F.conn:Disconnect(); F.conn = nil end
			-- retour au zoom d'avant (seulement si personne d'autre n'a changé ces réglages entre-temps)
			if same(pl.CameraMaxZoomDistance, 0.5) then pl.CameraMaxZoomDistance = F.max end
			if same(pl.CameraMinZoomDistance, 0.5) then
				local back = math.clamp(F.dist, F.min, F.max)
				pl.CameraMinZoomDistance = back            -- force la caméra à ressortir à la même distance
				task.delay(0.15, function()
					if same(pl.CameraMinZoomDistance, back) then pl.CameraMinZoomDistance = F.min end
				end)
			end
		end
	end
	Extra.holdScope = function()
