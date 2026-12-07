	-- 🧰 panneau (à gauche, là où il n'y a pas de bouton PvP) — style Settings
	local PW, PH = 300, 266
	local panel = new("Frame", { Name = "Panel", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.04, 0, 0.5, 0),
		Size = UDim2.fromOffset(PW, PH), BackgroundColor3 = T.Dark, BackgroundTransparency = 0.04, Active = true, ZIndex = 20 }, bg)
	corner(panel, UDim.new(0, 12))
	local _, VH = viewport()
	new("UIScale", { Scale = math.clamp(VH * 0.66 / PH, 0.6, 1.3) }, panel)
	new("TextLabel", { BackgroundTransparency = 1, Text = "PvP BUTTONS", Font = Enum.Font.FredokaOne, TextSize = 26,
		TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(18, 8), Size = UDim2.new(1, -36, 0, 40), ZIndex = 21 }, panel)
	new("TextLabel", { BackgroundTransparency = 1, Text = "Tap a button, then drag it where you want it.",
		FontFace = F.Medium, TextSize = 15, TextColor3 = T.Sub, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(18, 48), Size = UDim2.new(1, -36, 0, 38), ZIndex = 21 }, panel)
	-- carte : bouton choisi + taille
	local cardF = new("Frame", { Position = UDim2.fromOffset(14, 92), Size = UDim2.new(1, -28, 0, 94),
		BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.94, ZIndex = 21 }, panel)
	corner(cardF, UDim.new(0, 10))
	local selText = new("TextLabel", { BackgroundTransparency = 1, FontFace = F.Bold, TextSize = 18, TextColor3 = T.White,
		TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 0, 24),
		ZIndex = 22 }, cardF)
	local noneText = new("TextLabel", { BackgroundTransparency = 1, FontFace = F.Medium, TextSize = 15, TextColor3 = T.Sub,
		Text = "Then use the slider here to change its size.", TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(12, 40), Size = UDim2.new(1, -24, 0, 44), ZIndex = 22 }, cardF)
	local sizeRow = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 46),
		Size = UDim2.new(1, -24, 0, 34), ZIndex = 22 }, cardF)
	new("TextLabel", { BackgroundTransparency = 1, FontFace = F.Bold, TextSize = 15, TextColor3 = T.Sub, Text = "Size",
		TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(0, 44, 1, 0), ZIndex = 22 }, sizeRow)
	local track = new("TextButton", { Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 48, 0.5, 0), Size = UDim2.new(1, -110, 0, 10), BackgroundColor3 = T.Off, ZIndex = 22 }, sizeRow)
	corner(track, UDim.new(1, 0))
	local sizeFill = new("Frame", { BackgroundColor3 = T.Accent, BorderSizePixel = 0, ZIndex = 23 }, track)
	corner(sizeFill, UDim.new(1, 0))
	local sizeKnob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 24 }, track)
	corner(sizeKnob, UDim.new(1, 0))
	local sizeText = new("TextLabel", { BackgroundTransparency = 1, FontFace = F.Bold, TextSize = 16, TextColor3 = T.White,
		TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 54, 1, 0), ZIndex = 22 }, sizeRow)
	-- boutons 3D (mêmes que dans Settings)
	local row = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 200),
		Size = UDim2.new(1, -28, 0, 52), ZIndex = 21 }, panel)
