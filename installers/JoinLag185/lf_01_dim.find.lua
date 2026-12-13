	local dim = Instance.new("Frame")
	dim.Name                   = "Age"
	dim.Size                   = UDim2.new(1, 0, 1, 0)
	dim.BackgroundColor3       = P.bgB
	dim.BackgroundTransparency = 1
	dim.BorderSizePixel        = 0
	dim.ZIndex                 = 15
	dim:SetAttribute("NoFade", true)
	dim.Parent                 = body
	Instance.new("UICorner", dim).CornerRadius = UDim.new(0, 12)
	E.dim = dim
