			-- [StreakUI v3] bandeau doré avec le MOT « PERMANENT » (plus clair que le signe ♾)
			--   posé sur le bas du cercle ; le ✓ (réclamé) reste au-dessus
			local tag = label(ref.node, { Name = "PermTag", Text = "PERMANENT", TextSize = f(10, 11),
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, 0),
				Size = UDim2.fromOffset(NODE + f(8, 12), f(15, 17)),
				BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(205, 150, 20),
				TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.55, ZIndex = 35 })
			corner(tag, 5)
			local tg = Instance.new("UIGradient")
			tg.Rotation = 90
			tg.Color    = ColorSequence.new(Color3.fromRGB(255, 225, 120), Color3.fromRGB(200, 140, 15))
			tg.Parent   = tag
			-- le nom sous le cercle descend un peu pour ne pas être caché par le bandeau
			for _, c in ipairs(ref.node:GetChildren()) do
				if c:IsA("TextLabel") and c ~= tag and c.AnchorPoint.Y == 0 and c.Position.Y.Scale == 1 then
					c.Position = c.Position + UDim2.fromOffset(0, f(5, 6))
				end
			end
