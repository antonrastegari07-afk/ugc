	-- [Fixes129] 🔄 RECHARGEMENT : 3 petits points qui sautent en vague, à la place du nombre.
	--   Le signal vient de WeaponController (attribut PvPReloading sur le cadre). Les animations
	--   n'existent QUE pendant le rechargement, puis elles sont arrêtées.
	local oldDots = hud:FindFirstChild("PvPReloadDots")
	if oldDots then oldDots:Destroy() end
	local dots = Instance.new("Frame")
	dots.Name = "PvPReloadDots"; dots.BackgroundTransparency = 1; dots.Size = UDim2.fromScale(1, 1)
	dots.Visible = false; dots.ZIndex = box.ZIndex; dots.Parent = hud
	local dl = Instance.new("UIListLayout")
	dl.FillDirection = Enum.FillDirection.Horizontal; dl.SortOrder = Enum.SortOrder.LayoutOrder
	dl.HorizontalAlignment = Enum.HorizontalAlignment.Center; dl.VerticalAlignment = Enum.VerticalAlignment.Center
	dl.Padding = UDim.new(0.025, 0); dl.Parent = dots
	local dotList = {}
	for i = 1, 3 do
		local slot = Instance.new("Frame")
		slot.BackgroundTransparency = 1; slot.Size = UDim2.fromScale(0.09, 1); slot.LayoutOrder = i
		slot.ZIndex = dots.ZIndex; slot.Parent = dots
		local dot = Instance.new("Frame")
		dot.AnchorPoint = Vector2.new(0.5, 0.5); dot.Position = UDim2.fromScale(0.5, 0.6)
		dot.Size = UDim2.fromScale(1, 0.24); dot.BackgroundColor3 = AMMO_WHITE; dot.BorderSizePixel = 0
		dot.ZIndex = dots.ZIndex + 1; dot.Parent = slot
		local ar = Instance.new("UIAspectRatioConstraint")
		ar.AspectRatio = 1; ar.DominantAxis = Enum.DominantAxis.Height; ar.Parent = dot
		local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(1, 0); dc.Parent = dot
		dotList[i] = dot
	end
	local HOP = TweenInfo.new(0.26, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	local dotTweens, dotToken = {}, 0
	local function setReloading(on)
		dotToken += 1
		for _, tw in ipairs(dotTweens) do tw:Cancel() end
		table.clear(dotTweens)
		dots.Visible = on
		box.Visible = not on
		if not on then return end
		local my = dotToken
		for i, dot in ipairs(dotList) do
			dot.Position = UDim2.fromScale(0.5, 0.62)
			local tw = TweenService:Create(dot, HOP, { Position = UDim2.fromScale(0.5, 0.36) })
			table.insert(dotTweens, tw)
			-- décalage de départ = la vague
			task.delay((i - 1) * 0.13, function() if dotToken == my then tw:Play() end end)
		end
	end
	hud:GetAttributeChangedSignal("PvPReloading"):Connect(function()
		setReloading(hud:GetAttribute("PvPReloading") == true)
	end)
	setReloading(hud:GetAttribute("PvPReloading") == true)

	if clip then clip:GetPropertyChangedSignal("Text"):Connect(function() refresh(true) end) end