local function infoRow(icon, main, sub, order, color)
	local f = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.94, LayoutOrder = order }, list)
	corner(f, 10)
	new("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9),
		PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, f)
	if string.find(tostring(icon), "^rbxasset") then   -- 🖼️ [SubPopup v4] image du jeu
		new("ImageLabel", { Image = icon, BackgroundTransparency = 1, Size = UDim2.fromOffset(32, 32),
			ScaleType = Enum.ScaleType.Fit }, f)
	else
		text(f, { Text = icon, TextSize = 24, Size = UDim2.fromOffset(32, 32), TextXAlignment = Enum.TextXAlignment.Center,
			TextWrapped = false, TextColor3 = GOLD })
	end
	local col = new("Frame", { Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -42, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, f)
	new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, col)
	text(col, { Text = main, RichText = true, FontFace = F.Bold, TextSize = 17, TextColor3 = color or T.White,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 })
	if sub then
		text(col, { Text = sub, RichText = true, TextSize = 14, TextColor3 = T.Sub, Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 })
	end
	return f
end
