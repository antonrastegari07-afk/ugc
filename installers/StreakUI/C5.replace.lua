;(function()
	-- ============================================================
	-- 🔥 [StreakUI v1] FENÊTRE STREAK AU STYLE DES SETTINGS
	--    Même construction que le panneau Settings : titre en haut à gauche,
	--    bouton X rouge en 3D, cartes claires, petits titres de section soulignés,
	--    boutons 3D (socle sombre + face qui s'enfonce).
	--    Les COULEURS de la streak sont gardées : orange (feu), vert (claim /
	--    recover), rouge (streak perdue). Aucun nouveau local au niveau du script.
	-- ============================================================
	local S = { DEPTH = 4 }
	S.TOP     = 58
	S.HEADH   = HEAD_H + 16
	S.BTN     = f(50, 56)
	S.SEC_Y   = S.TOP + S.HEADH + 8
	S.TRACK_Y = S.SEC_Y + 30
	S.TRACKH  = TRACK_H + 12
	S.LOSTH   = f(70, 78)
	PH = S.TRACK_Y + S.TRACKH + 12 + S.BTN + 14      -- openPanel relit PH à chaque ouverture
	panel.Size = UDim2.new(0, panel.Size.X.Offset, 0, PH)

	-- Panneau : même fond que les Settings, filet orange (rouge si la streak est perdue)
	panel.BackgroundColor3       = Color3.fromRGB(9, 11, 16)
	panel.BackgroundTransparency = 0.3
	local pc = panel:FindFirstChildOfClass("UICorner")
	if pc then pc.CornerRadius = UDim.new(0, 12) end
	panelStroke.Thickness    = 2
	panelStroke.Transparency = 0.1

	local function corner(o, r)
		local c = o:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, r)
		c.Parent = o
		return c
	end
	local function card(props)
		local fr = Instance.new("Frame")
		fr.BackgroundColor3       = Color3.new(1, 1, 1)
		fr.BackgroundTransparency = 0.94
		fr.BorderSizePixel        = 0
		fr.ZIndex                 = 31
		for k, v in pairs(props) do fr[k] = v end
		fr.Parent = panel
		corner(fr, 10)
		return fr
	end
	-- Bouton 3D (recette des Settings). La face garde SA couleur : le dégradé assombrit juste le bas,
	-- donc les couleurs posées ailleurs (pulse vert du CLAIM, survol du recover) marchent toujours.
	local function make3D(btn, edgeColor, radius)
		local slot = Instance.new("Frame")
		slot.Name                   = btn.Name .. "Slot"
		slot.BackgroundTransparency = 1
		slot.ZIndex                 = 32
		slot.Visible                = btn.Visible
		slot.Parent                 = btn.Parent
		local edge = Instance.new("Frame")
		edge.Name             = "Edge"
		edge.Size             = UDim2.new(1, 0, 1, -S.DEPTH)
		edge.Position         = UDim2.fromOffset(0, S.DEPTH)
		edge.BackgroundColor3 = edgeColor
		edge.BorderSizePixel  = 0
		edge.ZIndex           = 32
		edge.Parent           = slot
		corner(edge, radius)
		btn.AnchorPoint = Vector2.new(0, 0)
		btn.Size        = UDim2.new(1, 0, 1, -S.DEPTH)
		btn.Position    = UDim2.fromOffset(0, 0)
		btn.ZIndex      = 33
		btn.Parent      = slot
		corner(btn, radius)
		for _, d in ipairs(btn:GetDescendants()) do
			if d:IsA("GuiObject") and d.ZIndex < 34 then d.ZIndex = 34 end
		end
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color    = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 150))
		g.Parent   = btn
		local function press(down) btn.Position = UDim2.fromOffset(0, down and S.DEPTH or 0) end
		btn.MouseButton1Down:Connect(function() press(true) end)
		btn.MouseButton1Up:Connect(function() press(false) end)
		btn.MouseLeave:Connect(function() press(false) end)
		btn.Activated:Connect(function() task.delay(0.08, function() press(false) end) end)
		-- le socle suit la visibilité du bouton (refreshUI cache / montre le bouton)
		btn:GetPropertyChangedSignal("Visible"):Connect(function() slot.Visible = btn.Visible end)
		return slot, edge, g
	end
	local function label(parent, props)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Font       = Enum.Font.FredokaOne
		l.TextColor3 = Color3.new(1, 1, 1)
		l.ZIndex     = 34
		for k, v in pairs(props) do l[k] = v end
		l.Parent = parent
		return l
	end

	-- ── Titre + bouton X (fermer, même quand des récompenses attendent) ──
	label(panel, { Name = "StreakTitle", Text = "DAILY STREAK", TextSize = 26, ZIndex = 31,
		Position = UDim2.fromOffset(18, 6), Size = UDim2.new(1, -90, 0, 46),
		TextXAlignment = Enum.TextXAlignment.Left })
	local xBtn = Instance.new("TextButton")
	xBtn.Name             = "Close"
	xBtn.Text             = ""
	xBtn.AutoButtonColor  = false
	xBtn.BackgroundColor3 = Color3.new(1, 1, 1)
	xBtn.BorderSizePixel  = 0
	xBtn.Parent           = panel
	label(xBtn, { Text = "X", TextSize = 22, Size = UDim2.fromScale(1, 1) })
	local xSlot, _, xGrad = make3D(xBtn, Color3.fromRGB(105, 12, 22), 10)
	xGrad.Color      = ColorSequence.new(Color3.fromRGB(245, 70, 65), Color3.fromRGB(180, 25, 35))
	xSlot.AnchorPoint = Vector2.new(1, 0)
	xSlot.Position    = UDim2.new(1, -12, 0, 8)
	xSlot.Size        = UDim2.fromOffset(44, 46)
	xBtn.Activated:Connect(function() closePanel() end)

	-- ── Carte du haut : icône · « 12 days streak » · Best · compte à rebours ──
	S.head = card({ Name = "StreakHeader", Position = UDim2.fromOffset(14, S.TOP), Size = UDim2.new(1, -28, 0, S.HEADH) })
	bigIcon.AnchorPoint = Vector2.new(0, 0.5)
	bigIcon.Position    = UDim2.new(0, 10, 0.5, 0)
	bigIcon.Parent      = S.head
	S.tx = HEAD_H + 22
	panelStreak.Position = UDim2.new(0, S.tx, 0, f(8, 10))
	panelStreak.Size     = UDim2.new(0.6, -S.tx, 0, f(30, 36))
	panelStreak.TextTruncate = Enum.TextTruncate.AtEnd
	panelStreak.Parent   = S.head
	bestLabel.Position = UDim2.new(0, S.tx, 0, f(38, 46))
	bestLabel.Size     = UDim2.new(0.6, -S.tx, 0, f(20, 24))
	bestLabel.Parent   = S.head
	nextDayLabel.AnchorPoint    = Vector2.new(1, 0.5)
	nextDayLabel.Position       = UDim2.new(1, -12, 0.5, 0)
	nextDayLabel.Size           = UDim2.new(0.4, -12, 1, -12)
	nextDayLabel.TextXAlignment = Enum.TextXAlignment.Right
	nextDayLabel.TextSize       = f(13, 15)
	nextDayLabel.ZIndex         = 32
	nextDayLabel.Parent         = S.head

	-- ── Petit titre de section souligné (comme dans les Settings) ──
	rewardTitle.Position       = UDim2.fromOffset(18, S.SEC_Y)
	rewardTitle.Size           = UDim2.new(1, -36, 0, 24)
	rewardTitle.TextYAlignment = Enum.TextYAlignment.Bottom
	local line = Instance.new("Frame")
	line.AnchorPoint            = Vector2.new(0, 1)
	line.Position               = UDim2.new(0, 0, 1, 4)
	line.Size                   = UDim2.new(1, 0, 0, 1)
	line.BackgroundColor3       = Color3.new(1, 1, 1)
	line.BackgroundTransparency = 0.85
	line.BorderSizePixel        = 0
	line.ZIndex                 = 31
	line.Parent                 = rewardTitle

	-- ── Carte de la piste des récompenses (barre de défilement orange sur PC) ──
	S.trackCard = card({ Name = "StreakTrackCard", Position = UDim2.fromOffset(14, S.TRACK_Y), Size = UDim2.new(1, -28, 0, S.TRACKH) })
	track.Parent   = S.trackCard
	track.Position = UDim2.fromOffset(4, 2)
	track.Size     = UDim2.new(1, -8, 1, -4)
	track.ScrollBarThickness         = isMobile and 0 or 5
	track.ScrollBarImageColor3       = Color3.fromRGB(255, 160, 30)
	track.ScrollBarImageTransparency = 0.3
	track.HorizontalScrollBarInset   = Enum.ScrollBarInset.ScrollBar

	-- ── Carte « streak perdue » : icône grise + numéro de l'ancienne streak + message ──
	S.lost = card({ Name = "StreakLostCard", Position = UDim2.fromOffset(14, S.SEC_Y), Size = UDim2.new(1, -28, 0, S.LOSTH), Visible = false })
	local LOST = S.LOSTH - 16
	local lostIcon = Instance.new("ImageLabel")
	lostIcon.Name                   = "LostIcon"
	lostIcon.AnchorPoint            = Vector2.new(0, 0.5)
	lostIcon.Position               = UDim2.new(0, 10, 0.5, 0)
	lostIcon.Size                   = UDim2.fromOffset(LOST, LOST)
	lostIcon.BackgroundTransparency = 1
	lostIcon.Image                  = ICON
	lostIcon.ZIndex                 = 32
	lostIcon.Parent                 = S.lost
	local lostGrad = Instance.new("UIGradient")
	lostGrad.Rotation = 90
	lostGrad.Color = ColorSequence.new(Color3.fromRGB(198, 198, 206), Color3.fromRGB(84, 84, 94))
	lostGrad.Parent = lostIcon
	local lostNum = label(lostIcon, { Name = "LostNumber", Text = "0", TextSize = f(22, 27),
		Size = UDim2.fromScale(1, 1), TextColor3 = Color3.fromRGB(245, 245, 250),
		TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0.15 })
	msgLabel.Parent         = S.lost
	msgLabel.Position       = UDim2.new(0, LOST + 24, 0, 0)
	msgLabel.Size           = UDim2.new(1, -(LOST + 34), 1, 0)
	msgLabel.TextXAlignment = Enum.TextXAlignment.Left
	msgLabel.TextSize       = f(15, 17)

	-- ── Bouton RECOVER en 3D (vert de la streak) ──
	local recCorner = recoverBtn:FindFirstChildOfClass("UICorner")
	if recCorner then recCorner:Destroy() end
	recoverStroke.Transparency = 1
	local recSlot = make3D(recoverBtn, Color3.fromRGB(12, 62, 26), 12)
	recSlot.Position = UDim2.fromOffset(14, S.SEC_Y + S.LOSTH + 12)
	recSlot.Size     = UDim2.new(1, -28, 0, f(60, 66))
	local IC = f(40, 46)
	recoverIconImg.AnchorPoint = Vector2.new(0, 0.5)
	recoverIconImg.Position    = UDim2.new(0, 10, 0.5, 0)
	recoverIconImg.Size        = UDim2.fromOffset(IC, IC)
	S.rx = IC + 22
	recoverText.Position       = UDim2.new(0, S.rx, 0, f(7, 9))
	recoverText.Size           = UDim2.new(1, -(S.rx + 12), 0, f(24, 27))
	recoverText.TextSize       = f(19, 22)
	label(recoverBtn, { Name = "RecoverSub", Text = "Get your streak back instantly",
		Position = UDim2.new(0, S.rx, 0, f(31, 36)), Size = UDim2.new(1, -(S.rx + 12), 0, f(18, 20)),
		TextSize = f(12, 14), TextColor3 = Color3.fromRGB(200, 255, 210),
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })

	-- ── Bouton OK / CLAIM en 3D (en bas, toute la largeur) ──
	local okCorner = okBtn:FindFirstChildOfClass("UICorner")
	if okCorner then okCorner:Destroy() end
	local okSlot, okEdge = make3D(okBtn, Color3.fromRGB(28, 30, 40), 12)
	okSlot.AnchorPoint = Vector2.new(0, 1)
	okSlot.Position    = UDim2.new(0, 14, 1, -14)
	okSlot.Size        = UDim2.new(1, -28, 0, S.BTN)
	okText.TextSize    = f(18, 21)

	local function paintOk()
		okStroke.Transparency = 1
		okText.TextColor3 = Color3.new(1, 1, 1)
		if claimMode then
			local n = #claimableList
			okText.Text            = (n > 1) and ("CLAIM ALL (" .. n .. ")") or "CLAIM"
			okBtn.BackgroundColor3 = Color3.fromRGB(40, 175, 75)
			okEdge.BackgroundColor3 = Color3.fromRGB(8, 65, 25)
		else
			okText.Text            = "OK"
			okBtn.BackgroundColor3 = Color3.fromRGB(88, 94, 112)
			okEdge.BackgroundColor3 = Color3.fromRGB(28, 30, 40)
		end
	end
	updateClaimButton = function()   -- (local du script : refreshTrack voit la nouvelle version)
		if not okBtn then return end
		claimMode = #claimableList > 0
		paintOk()
	end

	-- ── Badge du haut de l'écran en mode « Lost » ──
	local badgeGeo = nil
	local function setBadgeLost(lost)
		if lost then
			if not badgeGeo then
				badgeGeo = { streakLabel.Position, streakLabel.Size, subLabel.Visible }
			end
			subLabel.Visible = false
			streakLabel.Position = UDim2.new(streakLabel.Position.X.Scale, streakLabel.Position.X.Offset, 0, 0)
			streakLabel.Size = UDim2.new(streakLabel.Size.X.Scale, streakLabel.Size.X.Offset, 1, 0)
			streakLabel.Text       = "Lost"
			streakLabel.TextColor3 = Color3.fromRGB(255, 90, 90)
		elseif badgeGeo then
			streakLabel.Position = badgeGeo[1]
			streakLabel.Size     = badgeGeo[2]
			subLabel.Visible     = badgeGeo[3]
			badgeGeo = nil
		end
	end
	-- Ancienne streak (donnée par le serveur : FlameLostStreak), sinon la meilleure
	local function lostStreakValue()
		local v = tonumber(player:GetAttribute("FlameLostStreak"))
		if v and v > 0 then return v end
		return tonumber(player:GetAttribute("FlameHighScore")) or 0
	end

	local realRefreshUI = refreshUI
	refreshUI = function()
		realRefreshUI()
		local lost = player:GetAttribute("FlameCanRecover") == true
		if lost then
			local n = lostStreakValue()
			lostNum.Text     = tostring(n)
			lostNum.TextSize = (n >= 100) and f(18, 22) or f(22, 27)
			msgLabel.Text    = "You missed a day!\nGet your " .. n .. " day streak back before midnight."
		end
		S.lost.Visible      = lost
		S.trackCard.Visible = not lost
		setBadgeLost(lost)
		paintOk()
	end

	paintOk()
	refreshUI()