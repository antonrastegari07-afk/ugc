	label(bb, { Text = "🏆 TOP " .. CFG.TopSize .. " KILLS REWARD", TextSize = 20, TextColor3 = CFG.Gold,   -- [Fixes118] 14 → 20
		TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.3, Size = UDim2.new(1, 0, 0, 26), ZIndex = 1 })
	label(bb, { Text = CFG.Title, TextSize = 30, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.3,   -- [Fixes118] 20 → 30
		Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 38), ZIndex = 1 })
