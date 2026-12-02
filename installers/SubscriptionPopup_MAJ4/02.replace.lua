	if string.find(tostring(icon), "^rbxasset") then   -- 🖼️ [SubPopup v4] image du jeu
		new("ImageLabel", { Image = icon, BackgroundTransparency = 1, Size = UDim2.fromOffset(32, 32),
			ScaleType = Enum.ScaleType.Fit }, f)
	else
		text(f, { Text = icon, TextSize = 24, Size = UDim2.fromOffset(32, 32), TextXAlignment = Enum.TextXAlignment.Center,
			TextWrapped = false, TextColor3 = GOLD })
	end
