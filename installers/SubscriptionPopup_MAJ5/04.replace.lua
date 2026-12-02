-- [SubPopup v5] ligne repliable : on voit le TITRE, un clic montre le petit texte (moins chargé)
--   opts.accent = couleur de la carte (ex. abonnement ACTIF en vert) · opts.open = ouverte au départ
local function infoRow(icon, main, sub, order, color, opts)
	opts = opts or {}
	local accent = opts.accent
	local f = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = accent or Color3.new(1, 1, 1), BackgroundTransparency = accent and 0.2 or 0.94,
		LayoutOrder = order }, list)
	corner(f, 10)
	if accent then new("UIStroke", { Color = accent, Thickness = 2, Transparency = 0.1 }, f) end
	new("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9),
		PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, f)
	if string.find(tostring(icon), "^rbxasset") then   -- image du jeu
		new("ImageLabel", { Image = icon, BackgroundTransparency = 1, Size = UDim2.fromOffset(32, 32),
			ScaleType = Enum.ScaleType.Fit }, f)
	else   -- texte (AFK, +, Robux) avec un petit contour noir
		local ic = text(f, { Text = icon, Size = UDim2.fromOffset(32, 32), TextXAlignment = Enum.TextXAlignment.Center,
			TextWrapped = false, TextScaled = true, FontFace = F.Heavy, TextColor3 = GOLD })
		new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual }, ic)
	end
	local col = new("Frame", { Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -(sub and 72 or 42), 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, f)
	new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, col)
	text(col, { Text = main, RichText = true, FontFace = F.Bold, TextSize = 17, TextColor3 = color or T.White,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 })
	if sub then
		local sl = text(col, { Text = sub, RichText = true, TextSize = 14, TextColor3 = accent and T.White or T.Sub,
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 })
		local open = opts.open == true
		sl.Visible = open
		local sign = title(f, { Text = open and "-" or "+", TextSize = 24, AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(28, 32), TextXAlignment = Enum.TextXAlignment.Right })
		local hit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
			AutoButtonColor = false, ZIndex = 5 }, f)
		local baseT = f.BackgroundTransparency
		hit.Activated:Connect(function()
			open = not open
			sl.Visible = open
			sign.Text = open and "-" or "+"
			if open then sl.TextTransparency = 1 ; tween(sl, 0.25, { TextTransparency = 0 }) end
		end)
		hit.MouseEnter:Connect(function() f.BackgroundTransparency = math.max(0, baseT - 0.04) end)
		hit.MouseLeave:Connect(function() f.BackgroundTransparency = baseT end)
	end
	return f
end
