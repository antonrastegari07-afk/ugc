	-- 🧰 panneau (à gauche, là où il n'y a pas de bouton PvP) — style Settings
	-- [Fixes136] plus haut et défilant : 1) le bouton choisi (taille)  2) LOOK de tous les boutons
	--   (transparence, contour)  3) « Advanced colors », fermé par défaut, tout en bas
	local PW, PH = 300, 360
	local panel = new("Frame", { Name = "Panel", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.04, 0, 0.5, 0),
		Size = UDim2.fromOffset(PW, PH), BackgroundColor3 = T.Dark, BackgroundTransparency = 0.04, Active = true, ZIndex = 20 }, bg)
	corner(panel, UDim.new(0, 12))
	local _, VH = viewport()
	new("UIScale", { Scale = math.clamp(VH * 0.9 / PH, 0.6, 1.25) }, panel)
	new("TextLabel", { BackgroundTransparency = 1, Text = "PvP BUTTONS", Font = Enum.Font.FredokaOne, TextSize = 26,
		TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(18, 6), Size = UDim2.new(1, -36, 0, 38), ZIndex = 21 }, panel)
	local body = new("ScrollingFrame", { Name = "Body", BackgroundTransparency = 1, BorderSizePixel = 0,
		Position = UDim2.fromOffset(14, 46), Size = UDim2.new(1, -20, 1, -(46 + 72)),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 4, ScrollBarImageColor3 = Color3.new(1, 1, 1), ScrollBarImageTransparency = 0.6,
		Selectable = false, ZIndex = 21 }, panel)
	new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, body)
	new("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6) }, body)
	new("TextLabel", { BackgroundTransparency = 1, Text = "Tap a button, then drag it where you want it.",
		FontFace = F.Medium, TextSize = 15, TextColor3 = T.Sub, TextWrapped = true, LayoutOrder = 1,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		Size = UDim2.new(1, 0, 0, 38), ZIndex = 21 }, body)
	-- carte : bouton choisi + taille
	local cardF = new("Frame", { Size = UDim2.new(1, 0, 0, 94), LayoutOrder = 2,
		BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.94, ZIndex = 21 }, body)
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

	-- [Fixes136] 🎨 LOOK : réglé pour TOUS les boutons, aperçu en direct, sauvegardé avec SAVE
	local wl = {}   -- look en cours d'édition (CANCEL = rien ne change)
	for k, v in pairs(skin) do wl[k] = v end
	local refreshLook
	local function card(order)
		local f = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order,
			BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.94, ZIndex = 21 }, body)
		corner(f, UDim.new(0, 10))
		new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, f)
		new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 12) }, f)
		return f
	end
	local function label(parent, text, order, size, color)
		return new("TextLabel", { BackgroundTransparency = 1, FontFace = F.Bold, TextSize = size or 15,
			TextColor3 = color or T.Sub, Text = text, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
			Size = UDim2.new(1, 0, 0, (size or 15) + 6), LayoutOrder = order, ZIndex = 22 }, parent)
	end
	local lookF = card(3)
	label(lookF, "Look (all buttons)", 1, 18, T.White)
	-- curseur « Transparency » (au repos)
	local tRow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 2, ZIndex = 22 }, lookF)
	new("TextLabel", { BackgroundTransparency = 1, FontFace = F.Bold, TextSize = 15, TextColor3 = T.Sub, Text = "Transparency",
		TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(0, 96, 1, 0), ZIndex = 22 }, tRow)
	local tTrack = new("TextButton", { Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 100, 0.5, 0), Size = UDim2.new(1, -150, 0, 10), BackgroundColor3 = T.Off, ZIndex = 22 }, tRow)
	corner(tTrack, UDim.new(1, 0))
	local tFill = new("Frame", { BackgroundColor3 = T.Accent, BorderSizePixel = 0, ZIndex = 23 }, tTrack)
	corner(tFill, UDim.new(1, 0))
	local tKnob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 24 }, tTrack)
	corner(tKnob, UDim.new(1, 0))
	local tText = new("TextLabel", { BackgroundTransparency = 1, FontFace = F.Bold, TextSize = 16, TextColor3 = T.White,
		TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 46, 1, 0), ZIndex = 22 }, tRow)
	local function alphaFromX(x)
		local f = math.clamp((x - tTrack.AbsolutePosition.X) / math.max(1, tTrack.AbsoluteSize.X), 0, 1)
		wl.alpha = math.floor(f * 85 / 5 + 0.5) * 5
		refreshLook()
	end
	tTrack.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		body.ScrollingEnabled = false
		alphaFromX(input.Position.X)
		local mc, ec
		mc = UserInputService.InputChanged:Connect(function(m)
			if m == input or m.UserInputType == Enum.UserInputType.MouseMovement then alphaFromX(m.Position.X) end
		end)
		ec = UserInputService.InputEnded:Connect(function(m)
			if m == input or m.UserInputType == Enum.UserInputType.MouseButton1 then
				mc:Disconnect(); ec:Disconnect(); body.ScrollingEnabled = true
			end
		end)
	end)
	-- case à cocher « Outline »
	local olRow = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 3, ZIndex = 22 }, lookF)
	local box = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(26, 26), BackgroundColor3 = T.Off, Active = false, ZIndex = 22 }, olRow)
	corner(box, UDim.new(0, 7))
	local tickF = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), Active = false, ZIndex = 23 }, box)
	corner(tickF, UDim.new(0, 3))
	new("TextLabel", { BackgroundTransparency = 1, FontFace = F.Bold, TextSize = 15, TextColor3 = T.White,
		Text = "Outline (see your buttons better)", TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
		Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -36, 1, 0), Active = false, ZIndex = 22 }, olRow)
	olRow.Activated:Connect(function() wl.outline = 1 - wl.outline; refreshLook() end)
	-- aperçu : repos / appuyé / activé, sur un fond « jeu »
	local prev = new("Frame", { Size = UDim2.new(1, 0, 0, 80), LayoutOrder = 4, BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 22 }, lookF)
	corner(prev, UDim.new(0, 8))
	new("UIGradient", { Rotation = 90,
		Color = ColorSequence.new(Color3.fromRGB(125, 175, 225), Color3.fromRGB(95, 135, 85)) }, prev)
	local pDiscs = {}
	for i, m in ipairs({ { "idle", "Normal", "fire" }, { "press", "Pressed", "fire" }, { "on", "Active", "sprint" } }) do
		local holder = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new((i - 0.5) / 3, 0, 0, 6), Size = UDim2.fromOffset(46, 46), ZIndex = 23 }, prev)
		pDiscs[i] = { hole(holder, m[3]), m[1] }
		new("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new((i - 0.5) / 3, 0, 0, 55),
			Size = UDim2.fromOffset(84, 18), Text = m[2], FontFace = F.Bold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1),
			TextStrokeTransparency = 0.35, ZIndex = 23 }, prev)
	end
	-- « Advanced colors » : moins important → fermé, tout en bas
	local advB = new("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 38), LayoutOrder = 4,
		BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.94, ZIndex = 21 }, body)
	corner(advB, UDim.new(0, 10))
	new("TextLabel", { BackgroundTransparency = 1, FontFace = F.Bold, TextSize = 16, TextColor3 = T.Sub, Text = "Advanced colors",
		TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -84, 1, 0),
		Active = false, ZIndex = 22 }, advB)
	local advTxt = new("TextLabel", { BackgroundTransparency = 1, FontFace = F.Bold, TextSize = 15, TextColor3 = T.Accent,
		Text = "Show", TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 0), Size = UDim2.new(0, 60, 1, 0), Active = false, ZIndex = 22 }, advB)
	local advF = card(5)
	advF.Visible = false
	local swatchSets = {}
	local function swatchRow(text, order, colors, key)
		label(advF, text, order * 2 - 1)
		local grid = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order * 2, ZIndex = 22 }, advF)
		new("UIGridLayout", { CellSize = UDim2.fromOffset(26, 26), CellPadding = UDim2.fromOffset(7, 7),
			SortOrder = Enum.SortOrder.LayoutOrder }, grid)
		local set = { key = key, rings = {} }
		for i, c in ipairs(colors) do
			local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = c, LayoutOrder = i, ZIndex = 23 }, grid)
			corner(b, UDim.new(1, 0))
			set.rings[i] = new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 3, Transparency = 1,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
			b.Activated:Connect(function() wl[key] = i; refreshLook() end)
		end
		table.insert(swatchSets, set)
	end
	swatchRow("Pressed color", 1, SWATCH, "press")
	swatchRow("Active color (Aim, Sprint)", 2, SWATCH, "active")
	swatchRow("Icon when pressed", 3, ICONCOL, "icon")
	advB.Activated:Connect(function()
		advF.Visible = not advF.Visible
		advTxt.Text = advF.Visible and "Hide" or "Show"
	end)
	refreshLook = function()
		local f = math.clamp(wl.alpha / 85, 0, 1)
		tFill.Size = UDim2.fromScale(f, 1); tKnob.Position = UDim2.fromScale(f, 0.5); tText.Text = wl.alpha .. "%"
		tickF.Visible = wl.outline == 1
		box.BackgroundColor3 = (wl.outline == 1) and T.Accent or T.Off
		for _, d in ipairs(pDiscs) do discLook(d[1], d[2], wl) end
		for _, set in ipairs(swatchSets) do
			for i, r in pairs(set.rings) do r.Transparency = (wl[set.key] == i) and 0 or 1 end
		end
	end
	refreshLook()

	-- boutons 3D (mêmes que dans Settings) — [Fixes136] collés en bas du panneau
	local row = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -12),
		Size = UDim2.new(1, -28, 0, 52), ZIndex = 21 }, panel)
