		local tl = label(tag, { Text = "TOOL", TextSize = 16, TextColor3 = GOLD_HI, Size = UDim2.fromScale(1, 1),
			TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 12 })
		H.tstroke(tl, 1.2)
		-- [Noel177] 🔍 cliquer sur la carte du marteau → la page où TON perso fait le rebond (comme la faux)
		hammerInfo.i = i
		local openB = new("TextButton", { Name = "InfoButton", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
			AutoButtonColor = false, ZIndex = 13 }, box)
		openB.MouseEnter:Connect(function() tween(boxScale, 0.15, { Scale = 1.04 }, Enum.EasingStyle.Quad) end)
		openB.MouseLeave:Connect(function() tween(boxScale, 0.15, { Scale = 1 }, Enum.EasingStyle.Quad) end)
		openB.Activated:Connect(function() if hammerInfo.open then hammerInfo.open() end end)
		-- 👁️ « ▶ VIEW » : apparaît et disparaît en fondu tant que le marteau n'est pas à toi (donne envie de cliquer)
		local vw = new("Frame", { Name = "ViewHint", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.45, 0),
			Size = UDim2.fromOffset(140, 44), BackgroundTransparency = 1, Visible = false, ZIndex = 12 }, box)
		local vl = label(vw, { Name = "ViewText", Text = "▶ VIEW", FontFace = F.Black, TextSize = 30, TextColor3 = WHITE,
			Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 1, ZIndex = 13 })
		hammerInfo.viewHint, hammerInfo.viewText, hammerInfo.viewStroke = vw, vl, H.tstroke(vl, 2, DARKRED)
		hammerInfo.viewStroke.Transparency = 1
