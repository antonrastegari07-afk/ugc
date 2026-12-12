		hammerInfo.viewHint, hammerInfo.viewText, hammerInfo.viewStroke = vw, vl, H.tstroke(vl, 2, DARKRED)
		hammerInfo.viewStroke.Transparency = 1
		-- [Noel180] 📦 stock limité : « 1,234 / 3,000 LEFT » sous le prix (réglé dans HAMMER_CONFIG ▸ Stock)
		local pill = new("Frame", { Name = "StockPill", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, IMG_H + PRICE_H + 12),
			Size = UDim2.new(1, -6, 0, 26), BackgroundTransparency = 1, Visible = false, ZIndex = 6 }, card)
		local sl = label(pill, { Name = "Stock", Text = "", FontFace = F.Black, TextSize = 20, Size = UDim2.new(1, -4, 1, 0),
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), TextScaled = true,
			TextColor3 = GOLD_HI, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 7 })
		new("UITextSizeConstraint", { MaxTextSize = 20 }, sl)
		H.tstroke(sl, 2, DARKRED)
		hammerInfo.stockL = sl
