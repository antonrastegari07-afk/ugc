	xBtn.Activated:Connect(function() closePanel() end)

	-- ❔ [StreakUI v2] bouton « ? » : explique simplement les récompenses (temporaires, permanentes,
	--    points, spins, boosts), comment on les gagne et si on les garde
	local qBtn = Instance.new("TextButton")
	qBtn.Name             = "Info"
	qBtn.Text             = ""
	qBtn.AutoButtonColor  = false
	qBtn.BackgroundColor3 = Color3.new(1, 1, 1)
	qBtn.BorderSizePixel  = 0
	qBtn.Parent           = panel
	label(qBtn, { Text = "?", TextSize = 24, Size = UDim2.fromScale(1, 1) })
	local qSlot, _, qGrad = make3D(qBtn, Color3.fromRGB(12, 48, 110), 10)
	qGrad.Color       = ColorSequence.new(Color3.fromRGB(55, 145, 240), Color3.fromRGB(20, 85, 180))
	qSlot.AnchorPoint = Vector2.new(1, 0)
	qSlot.Position    = UDim2.new(1, -64, 0, 8)
	qSlot.Size        = UDim2.fromOffset(44, 46)

	S.info = Instance.new("ScrollingFrame")
	S.info.Name                   = "StreakInfo"
	S.info.Position               = UDim2.fromOffset(10, S.TOP)
	S.info.Size                   = UDim2.new(1, -20, 1, -(S.TOP + 10))
	S.info.BackgroundColor3       = Color3.fromRGB(9, 11, 16)
	S.info.BackgroundTransparency = 0.02
	S.info.BorderSizePixel        = 0
	S.info.ScrollBarThickness     = 4
	S.info.ScrollBarImageColor3   = Color3.fromRGB(255, 160, 30)
	S.info.CanvasSize             = UDim2.new()
	S.info.AutomaticCanvasSize    = Enum.AutomaticSize.Y
	S.info.ScrollingDirection     = Enum.ScrollingDirection.Y
	S.info.Visible                = false
	S.info.ZIndex                 = 40
	S.info.Parent                 = panel
	corner(S.info, 10)
	do
		local l = Instance.new("UIListLayout")
		l.Padding   = UDim.new(0, 6)
		l.SortOrder = Enum.SortOrder.LayoutOrder
		l.Parent    = S.info
		local p = Instance.new("UIPadding")
		p.PaddingTop, p.PaddingBottom = UDim.new(0, 6), UDim.new(0, 10)
		p.PaddingLeft, p.PaddingRight = UDim.new(0, 6), UDim.new(0, 10)
		p.Parent = S.info
	end
	-- une image par type de récompense (prise dans StreakRewardsConfig)
	local IMG = {}
	if StreakRewardsConfig and type(StreakRewardsConfig.Rewards) == "table" then
		for day = 1, TOTAL do
			local r = StreakRewardsConfig.Rewards[day]
			if r and r.image and not IMG[r.type] then IMG[r.type] = r.image end
		end
	end
	local function infoRow(order, icon, head, body, col)
		local fr = Instance.new("Frame")
		fr.Size                   = UDim2.new(1, 0, 0, 0)
		fr.AutomaticSize          = Enum.AutomaticSize.Y
		fr.BackgroundColor3       = Color3.new(1, 1, 1)
		fr.BackgroundTransparency = 0.94
		fr.BorderSizePixel        = 0
		fr.LayoutOrder            = order
		fr.ZIndex                 = 41
		fr.Parent                 = S.info
		corner(fr, 10)
		local IC = f(36, 42)
		if type(icon) == "string" and icon:find("rbxasset", 1, true) then
			local im = Instance.new("ImageLabel")
			im.BackgroundTransparency = 1
			im.Image    = icon
			im.Position = UDim2.fromOffset(8, 8)
			im.Size     = UDim2.fromOffset(IC, IC)
			im.ZIndex   = 42
			im.Parent   = fr
		else
			label(fr, { Text = icon or "", TextSize = f(24, 28), Font = Enum.Font.GothamMedium,
				Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(IC, IC), ZIndex = 42 })
		end
		local colF = Instance.new("Frame")
		colF.BackgroundTransparency = 1
		colF.Position      = UDim2.fromOffset(IC + 18, 0)
		colF.Size          = UDim2.new(1, -(IC + 26), 0, 0)
		colF.AutomaticSize = Enum.AutomaticSize.Y
		colF.ZIndex        = 41
		colF.Parent        = fr
		local l = Instance.new("UIListLayout")
		l.Padding   = UDim.new(0, 2)
		l.SortOrder = Enum.SortOrder.LayoutOrder
		l.Parent    = colF
		local p = Instance.new("UIPadding")
		p.PaddingTop, p.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
		p.Parent = colF
		label(colF, { Text = head, TextSize = f(16, 18), TextColor3 = col or Color3.new(1, 1, 1),
			Size = UDim2.new(1, 0, 0, f(20, 22)), TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1, ZIndex = 42 })
		label(colF, { Text = body, TextSize = f(13, 15), TextColor3 = Color3.fromRGB(205, 208, 216),
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2, ZIndex = 42 })
	end
	label(S.info, { Text = "HOW IT WORKS", TextSize = 14, TextColor3 = Color3.fromRGB(255, 195, 90),
		Size = UDim2.new(1, 0, 0, 22), TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 0, ZIndex = 42 })
	local ORANGE, GREEN, GOLDC = Color3.fromRGB(255, 190, 60), Color3.fromRGB(120, 235, 150), Color3.fromRGB(255, 215, 70)
	infoRow(1, ICON, "Play every day", "Join once a day: your streak goes up by 1. A new day starts at midnight (your time). Staying in the game works too.", ORANGE)
	infoRow(2, "💔", "Missed a day?", "Your streak is lost. You can get it back the same day with Recover Streak. If not, it starts again at 1.", Color3.fromRGB(255, 110, 110))
	infoRow(3, "🎁", "Claim your rewards", "Reach a day with a gift, then press CLAIM. No rush: a reward waits for you until you claim it.", GREEN)
	infoRow(4, IMG.points, "Points", "Added to your points right away. They are yours forever.", GOLDC)
	infoRow(5, IMG.spins, "Free Spins", "Added to your spins. Use them whenever you want.", GOLDC)
	infoRow(6, IMG.boost, "Boosts", "You earn points faster (x2, x5...) for 30 minutes. After that, it stops.", GOLDC)
	infoRow(7, IMG.tool, "1-Day Weapons  ⏳", "Yours for 1 day only. Weapons only work in 1v1 fights.", Color3.fromRGB(255, 200, 90))
	-- [StreakUI v3] le SEUL ♾️ gardé : ici, pour que le joueur fasse le lien avec le mot PERMANENT
	infoRow(8, IMG.perm or "♾️", "♾️  PERMANENT Rewards",
		"Days with the gold PERMANENT tag. Yours as long as your streak lasts! Weapons work in 1v1 fights. Slap Hand and coils go in your backpack."
		.. " If you lose your streak, you lose them. Reach the day again to win them back.", GOLDC)
	do
		local okInfo = Instance.new("TextButton")
		okInfo.Name             = "InfoOk"
		okInfo.Text             = ""
		okInfo.AutoButtonColor  = false
		okInfo.BackgroundColor3 = Color3.fromRGB(40, 175, 75)
		okInfo.BorderSizePixel  = 0
		okInfo.Parent           = S.info
		label(okInfo, { Text = "GOT IT", TextSize = f(17, 19), Size = UDim2.fromScale(1, 1) })
		local okInfoSlot = make3D(okInfo, Color3.fromRGB(8, 65, 25), 10)
		okInfoSlot.Size        = UDim2.new(1, 0, 0, f(46, 50))
		okInfoSlot.LayoutOrder = 99
		okInfoSlot.ZIndex      = 41
		okInfoSlot.Edge.ZIndex = 41
		okInfo.ZIndex          = 42
		for _, d in ipairs(okInfo:GetDescendants()) do
			if d:IsA("GuiObject") then d.ZIndex = 43 end
		end
		okInfo.Activated:Connect(function() S.info.Visible = false end)
	end
	qBtn.Activated:Connect(function()
		S.info.Visible = not S.info.Visible
		if S.info.Visible then S.info.CanvasPosition = Vector2.new(0, 0) end
	end)
	panel:GetPropertyChangedSignal("Visible"):Connect(function()
		if not panel.Visible then S.info.Visible = false end
	end)

	-- ♾️ [StreakUI v2] petit badge doré sur les jours à récompense PERMANENTE
	for day = 1, TOTAL do
		local ref = nodeRefs[day]
		if ref and ref.reward and ref.reward.type == "perm" then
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
