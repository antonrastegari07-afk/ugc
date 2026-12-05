					c.Position = c.Position + UDim2.fromOffset(0, f(5, 6))
				end
			end
		end
	end

	-- ✨ [StreakUI v4] jours PERMANENTS façon VIP : cercle doré, anneau doré avec un reflet qui tourne,
	--    petites étincelles qui scintillent. Animé seulement quand la fenêtre est ouverte (30 fois / s).
	do
		local GOLD1, GOLD2, WHITE = Color3.fromRGB(255, 215, 90), Color3.fromRGB(200, 135, 15), Color3.fromRGB(255, 250, 225)
		local shine, sparks = {}, {}
		local ANG = { -35, 10, 165, 215 }   -- autour du cercle (pas en bas : bandeau PERMANENT et ✓)
		for day = 1, TOTAL do
			local ref = nodeRefs[day]
			if ref and ref.reward and ref.reward.type == "perm" then
				local tint = Instance.new("Frame")              -- fond doré (l'image reste par-dessus)
				tint.Name                   = "PermGold"
				tint.Size                   = UDim2.fromScale(1, 1)
				tint.BackgroundColor3       = Color3.new(1, 1, 1)
				tint.BackgroundTransparency = 0.5
				tint.BorderSizePixel        = 0
				tint.ZIndex                 = 33
				tint.Parent                 = ref.node
				Instance.new("UICorner", tint).CornerRadius = UDim.new(1, 0)
				local tg = Instance.new("UIGradient")
				tg.Rotation = 45
				tg.Color    = ColorSequence.new(GOLD1, GOLD2)
				tg.Parent   = tint

				local ring = Instance.new("Frame")              -- anneau doré autour du cercle
				ring.Name                   = "PermRing"
				ring.AnchorPoint            = Vector2.new(0.5, 0.5)
				ring.Position               = UDim2.fromScale(0.5, 0.5)
				ring.Size                   = UDim2.new(1, 8, 1, 8)
				ring.BackgroundTransparency = 1
				ring.ZIndex                 = 33
				ring.Parent                 = ref.node
				Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
				local rs = Instance.new("UIStroke")
				rs.Thickness = 3
				rs.Color     = Color3.new(1, 1, 1)
				rs.Parent    = ring
				local rg = Instance.new("UIGradient")          -- le reflet blanc qui tourne
				rg.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, GOLD2), ColorSequenceKeypoint.new(0.42, GOLD1),
					ColorSequenceKeypoint.new(0.5, WHITE), ColorSequenceKeypoint.new(0.58, GOLD1),
					ColorSequenceKeypoint.new(1, GOLD2) })
				rg.Parent = rs
				table.insert(shine, rg)

				for i, a in ipairs(ANG) do                      -- étincelles ✦
					local r = math.rad(a)
					local s = label(ref.node, { Name = "PermSpark", Text = "✦", TextSize = f(8, 9), TextColor3 = WHITE,
						AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(f(18, 20), f(18, 20)),
						Position = UDim2.fromScale(0.5 + 0.58 * math.cos(r), 0.5 + 0.58 * math.sin(r)),
						TextTransparency = 1, ZIndex = 36 })
					table.insert(sparks, { l = s, ph = (i - 1) * 0.27 + day * 0.11 })
				end
			end
		end
		if #shine > 0 then
			local acc, t = 0, 0
			RunService.Heartbeat:Connect(function(dt)
				if not panel.Visible then return end
				acc += dt
				if acc < 1 / 30 then return end
				t += acc
				acc = 0
				local rot = (t * 120) % 360
				for _, g in ipairs(shine) do g.Rotation = rot end
				for _, s in ipairs(sparks) do
					local x = (t * 0.75 + s.ph) % 1               -- chaque étincelle brille 1 fois / 1,3 s
					local k = x < 0.35 and math.sin(x / 0.35 * math.pi) or 0
					s.l.TextTransparency = 1 - k
					s.l.Rotation         = x * 180
					s.l.TextSize         = math.floor(f(8, 9) + k * f(9, 10))
				end
			end)
		end
	end
