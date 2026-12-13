	-- [ShopLag186] reconstruit tout de suite seulement s'il est construit et à l'écran ; sinon à la prochaine ouverture
	local function refresh186()
		if built and (shown or not inPG186) then buildGlow() else stale = true end
	end
	imageLabel:GetPropertyChangedSignal("Image"):Connect(function()
		if CONFIG.glowMode == "image" then refresh186() end
	end)
