	-- 1) lueur douce qui s'étale
	local glow=Instance.new("Frame"); glow.AnchorPoint=Vector2.new(0.5,0.5)
	glow.Position=UDim2.new(0.5,0,0.5,0); glow.Size=UDim2.fromOffset(S*0.5,S*0.5)
	glow.BackgroundColor3=col; glow.BackgroundTransparency=0.45; glow.BorderSizePixel=0; glow.Parent=root
	local gc=Instance.new("UICorner"); gc.CornerRadius=UDim.new(1,0); gc.Parent=glow
	TweenService:Create(glow, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{ Size=UDim2.fromOffset(S*2.2,S*2.2), BackgroundTransparency=1 }):Play()
	-- 2) double onde
	local r1, s1 = circle(S*0.8, col, 0.1, 3)
	TweenService:Create(r1, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{ Size=UDim2.fromOffset(S*2.6,S*2.6) }):Play()
	TweenService:Create(s1, TweenInfo.new(0.35), { Transparency=1 }):Play()
	task.delay(0.07, function()
		local r2, s2 = circle(S*0.55, Color3.new(1,1,1), 0.25, 2)
		TweenService:Create(r2, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ Size=UDim2.fromOffset(S*1.9,S*1.9) }):Play()
		TweenService:Create(s2, TweenInfo.new(0.3), { Transparency=1 }):Play()
	end)
	-- 3) icône