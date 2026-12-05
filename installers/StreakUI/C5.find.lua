;(function()

	-- ────────────────────────────────────────────────────────
	-- Helpers de style
	-- ────────────────────────────────────────────────────────

	--  Relief : clair en haut, sombre en bas. Multiplié par la couleur
	--  du bouton, donc valable pour le vert du claim, le vert du
	--  recover et le gris du OK, sans une seule ligne par cas.
	local function relief(inst, bottom)
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.52, Color3.fromRGB(236, 236, 236)),
			ColorSequenceKeypoint.new(1.00, Color3.new(bottom, bottom, bottom)),
		})
		g.Parent = inst
		return g
	end

	--  Reflet qui balaie le bouton. Il vit sur un calque enfant : un
	--  GuiObject ne peut porter qu'UN seul UIGradient, et celui du
	--  bouton sert déjà au relief.
	local function sheenOn(btn, radius, zIndex)
		btn.ClipsDescendants = true
		local layer = Instance.new("Frame")
		layer.Name                   = "Sheen"
		layer.Size                   = UDim2.new(1, 0, 1, 0)
		layer.BackgroundColor3       = Color3.fromRGB(255, 255, 255)
		layer.BorderSizePixel        = 0
		layer.ZIndex                 = zIndex
		layer.Parent                 = btn
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius)
		c.Parent = layer
		local g = Instance.new("UIGradient")
		g.Rotation = 18
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0.00, 1),
			NumberSequenceKeypoint.new(0.40, 1),
			NumberSequenceKeypoint.new(0.50, 0.80),
			NumberSequenceKeypoint.new(0.60, 1),
			NumberSequenceKeypoint.new(1.00, 1),
		})
		g.Offset = Vector2.new(-1.2, 0)
		g.Parent = layer
		return g
	end

	--  Survol + enfoncement.
	--
	--  Le survol passe par un VOILE BLANC posé sur le bouton, jamais par
	--  BackgroundColor3 ni par le UIStroke. C'est ce qui lui permet de
	--  coexister avec tout le reste sans une seule condition : le pulse
	--  vert du Heartbeat écrit la couleur de fond en continu, paintOk
	--  écrit la couleur du contour, et le recover a déjà ses propres
	--  handlers de couleur. Le voile se superpose à tout ça.
	--
	--  L'échelle passe par UIScale : la mise en page du panneau n'est
	--  jamais recalculée.
	local function interactive(btn, radius, zIndex, low, high)
		local veil = Instance.new("Frame")
		veil.Name                   = "HoverVeil"
		veil.Size                   = UDim2.new(1, 0, 1, 0)
		veil.BackgroundColor3       = Color3.fromRGB(255, 255, 255)
		veil.BackgroundTransparency = 1
		veil.BorderSizePixel        = 0
		veil.ZIndex                 = zIndex
		veil.Parent                 = btn
		local vc = Instance.new("UICorner")
		vc.CornerRadius = UDim.new(0, radius)
		vc.Parent = veil

		local s = btn:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
		s.Parent = btn

		local function to(scale, veilT)
			local i = TweenInfo.new(0.11, Enum.EasingStyle.Quad)
			TweenService:Create(s,    i, { Scale = scale }):Play()
			TweenService:Create(veil, i, { BackgroundTransparency = veilT }):Play()
		end

		--  MouseEnter ne se déclenche pas au doigt. Au relâchement on
		--  revient donc au repos sur mobile (le curseur n'est nulle part)
		--  et à l'état survolé sur PC (le curseur est encore dessus) —
		--  sans ça, un bouton tapé sur mobile restait éclairci pour
		--  toujours, MouseLeave n'arrivant jamais.
		btn.MouseEnter:Connect(function() to(high, 0.88) end)
		btn.MouseLeave:Connect(function() to(1, 1) end)
		btn.MouseButton1Down:Connect(function() to(low, 0.78) end)
		btn.MouseButton1Up:Connect(function()
			if isMobile then to(1, 1) else to(high, 0.88) end
		end)
		return s
	end

	-- ────────────────────────────────────────────────────────
	-- 1. RECOVER STREAK
	-- ────────────────────────────────────────────────────────

	--  Le message remonte pour laisser la place au badge de streak
	--  perdue, qui vient se loger juste au-dessus du bouton.
	msgLabel.Position   = UDim2.new(0, 14, 1, -f(230, 260))
	msgLabel.Size       = UDim2.new(1, -28, 0, f(44, 48))
	msgLabel.TextSize   = f(15, 17)

	recoverBtn.Size     = UDim2.new(1, -32, 0, f(58, 66))
	recoverBtn.Position = UDim2.new(0, 16, 1, -f(122, 138))

	local recCorner = recoverBtn:FindFirstChildOfClass("UICorner")
	if recCorner then recCorner.CornerRadius = UDim.new(0, 16) end

	recoverStroke.Color        = Color3.fromRGB(150, 245, 170)
	recoverStroke.Thickness    = 1.5
	recoverStroke.Transparency = 0.25

	relief(recoverBtn, 0.70)
	--  Ordre des calques dans le bouton : reflet (31) < voile de survol
	--  (32) < contenu (33+). Deux calques au même ZIndex se départagent
	--  par l'ordre de création — on ne laisse pas ça au hasard.
	local recSheen = sheenOn(recoverBtn, 16, 31)
	interactive(recoverBtn, 16, 32, 0.975, 1.012)

	--  L'icône reçoit une pastille sombre : elle reste lisible quelle
	--  que soit la couleur de l'image, et le bouton gagne un point
	--  d'ancrage visuel à gauche.
	local chipSize = f(44, 50)
	local chip = Instance.new("Frame")
	chip.Name                   = "IconChip"
	chip.AnchorPoint            = Vector2.new(0, 0.5)
	chip.Position               = UDim2.new(0, f(7, 9), 0.5, 0)
	chip.Size                   = UDim2.new(0, chipSize, 0, chipSize)
	chip.BackgroundColor3       = Color3.fromRGB(0, 0, 0)
	chip.BackgroundTransparency = 0.72
	chip.BorderSizePixel        = 0
	chip.ZIndex                 = 33
	chip.Parent                 = recoverBtn
	local chipC = Instance.new("UICorner")
	chipC.CornerRadius = UDim.new(0, 12)
	chipC.Parent = chip

	recoverIconImg.Size        = UDim2.new(0, chipSize - f(8, 10), 0, chipSize - f(8, 10))
	recoverIconImg.Position    = UDim2.new(0.5, 0, 0.5, 0)
	recoverIconImg.AnchorPoint = Vector2.new(0.5, 0.5)
	recoverIconImg.ZIndex      = 34
	recoverIconImg.Parent      = chip

	--  Titre resserré + sous-titre : on dit ce que ça fait, pas juste
	--  le nom du bouton.
	local textX = f(7, 9) + chipSize + f(10, 12)
	recoverText.Position       = UDim2.new(0, textX, 0, f(9, 11))
	recoverText.Size           = UDim2.new(1, -(textX + f(30, 34)), 0, f(22, 25))
	recoverText.TextSize       = f(18, 21)
	recoverText.TextYAlignment = Enum.TextYAlignment.Center
	recoverText.ZIndex         = 33

	local recSub = Instance.new("TextLabel")
	recSub.Name                   = "RecoverSub"
	recSub.BackgroundTransparency = 1
	recSub.Position               = UDim2.new(0, textX, 0, f(30, 35))
	recSub.Size                   = UDim2.new(1, -(textX + f(30, 34)), 0, f(18, 20))
	recSub.Text                   = "Get your streak back instantly"
	recSub.Font                   = Enum.Font.FredokaOne
	recSub.TextSize               = f(11, 13)
	recSub.TextColor3             = Color3.fromRGB(200, 255, 210)
	recSub.TextXAlignment         = Enum.TextXAlignment.Left
	recSub.TextTruncate           = Enum.TextTruncate.AtEnd
	recSub.ZIndex                 = 33
	recSub.Parent                 = recoverBtn

	--  Chevron dessiné (2 barres) : FredokaOne n'a pas le glyphe ›,
	--  comme pour la flèche du sélecteur de feedback.
	local chev = Instance.new("Frame")
	chev.AnchorPoint            = Vector2.new(1, 0.5)
	chev.Position               = UDim2.new(1, -f(14, 16), 0.5, 0)
	chev.Size                   = UDim2.new(0, 14, 0, 18)
	chev.BackgroundTransparency = 1
	chev.ZIndex                 = 33
	chev.Parent                 = recoverBtn
	for _, cfg in ipairs({ { 45, -4 }, { -45, 4 } }) do
		local bar = Instance.new("Frame")
		bar.AnchorPoint      = Vector2.new(0.5, 0.5)
		bar.Position         = UDim2.new(0.5, 0, 0.5, cfg[2])
		bar.Size             = UDim2.new(0, 11, 0, 3)
		bar.Rotation         = cfg[1]
		bar.BackgroundColor3 = Color3.fromRGB(220, 255, 228)
		bar.BorderSizePixel  = 0
		bar.ZIndex           = 34
		bar.Parent           = chev
		local bc = Instance.new("UICorner")
		bc.CornerRadius = UDim.new(1, 0)
		bc.Parent = bar
	end

	-- ────────────────────────────────────────────────────────
	-- 2. BADGE « STREAK PERDUE » (au-dessus du bouton recover)
	-- ────────────────────────────────────────────────────────
	--  L'icône de streak, éteinte par un dégradé gris, avec le nombre
	--  perdu écrit dessus. C'est ce que le joueur récupère s'il paie :
	--  il doit le voir, pas le déduire du texte.
	--
	--  Il est parenté au PANEL et non au bouton : recoverBtn est passé
	--  en ClipsDescendants pour le reflet, un enfant qui dépasse serait
	--  rogné.
	local LOST = f(48, 58)

	local lostWrap = Instance.new("Frame")
	lostWrap.Name                   = "LostStreakBadge"
	lostWrap.AnchorPoint            = Vector2.new(0.5, 1)
	lostWrap.Position               = UDim2.new(0.5, 0, 1, -f(130, 146))
	lostWrap.Size                   = UDim2.new(0, LOST, 0, LOST)
	lostWrap.BackgroundTransparency = 1
	lostWrap.Visible                = false
	lostWrap.ZIndex                 = 32
	lostWrap.Parent                 = panel

	local lostIcon = Instance.new("ImageLabel")
	lostIcon.Name                   = "LostIcon"
	lostIcon.Size                   = UDim2.new(1, 0, 1, 0)
	lostIcon.BackgroundTransparency = 1
	lostIcon.Image                  = ICON
	lostIcon.ZIndex                 = 32
	lostIcon.Parent                 = lostWrap

	--  🩶 LE dégradé gris : il multiplie la couleur de l'image, donc la
	--  flamme devient cendre sans avoir besoin d'une deuxième texture.
	local lostGrad = Instance.new("UIGradient")
	lostGrad.Rotation = 90
	lostGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(198, 198, 206)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(136, 136, 146)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB( 84,  84,  94)),
	})
	lostGrad.Parent = lostIcon

	local lostNum = Instance.new("TextLabel")
	lostNum.Name                   = "LostNumber"
	lostNum.Size                   = UDim2.new(1, 0, 1, 0)
	lostNum.BackgroundTransparency = 1
	lostNum.Text                   = "0"
	lostNum.Font                   = Enum.Font.FredokaOne
	lostNum.TextSize               = f(22, 27)
	lostNum.TextColor3             = Color3.fromRGB(245, 245, 250)
	lostNum.TextStrokeColor3       = Color3.fromRGB(0, 0, 0)
	lostNum.TextStrokeTransparency = 0.15
	lostNum.ZIndex                 = 33
	lostNum.Parent                 = lostWrap

	--  D'où vient le nombre ? On essaie les noms d'attribut les plus
	--  probables avant de retomber sur le record. Si ton serveur expose
	--  la streak perdue sous un autre nom, ajoute-le en tête de liste —
	--  c'est la seule ligne à changer.
	local function lostStreakValue()
		for _, attr in ipairs({
			"FlameLostStreak", "FlameRecoverStreak",
			"FlamePendingStreak", "FlameLastStreak",
			}) do
			local v = tonumber(player:GetAttribute(attr))
			if v and v > 0 then return v end
		end
		local cur = tonumber(player:GetAttribute("FlameStreak")) or 0
		if cur > 0 then return cur end
		return tonumber(player:GetAttribute("FlameHighScore")) or 0
	end

	-- ────────────────────────────────────────────────────────
	-- 3. OK / CLAIM
	-- ────────────────────────────────────────────────────────

	okBtn.Size     = UDim2.new(1, -32, 0, f(48, 54))
	okBtn.Position = UDim2.new(0, 16, 1, -f(56, 64))

	local okCorner = okBtn:FindFirstChildOfClass("UICorner")
	if okCorner then okCorner.CornerRadius = UDim.new(0, 14) end

	relief(okBtn, 0.74)
	local okSheen = sheenOn(okBtn, 14, 31)
	interactive(okBtn, 14, 32, 0.97, 1.015)

	--  okText passe au-dessus du reflet et gagne un contour noir léger :
	--  en mode CLAIM le fond pulse, le texte doit rester net à chaque
	--  image du pulse.
	okText.ZIndex                 = 34
	okText.TextSize               = f(17, 20)
	okText.TextStrokeColor3       = Color3.fromRGB(0, 0, 0)
	okText.TextStrokeTransparency = 0.7

	--  Le compte à rebours remonte : le bouton OK a grandi.
	nextDayLabel.Position = UDim2.new(0.5, 0, 1, -f(62, 72))

	--  Un seul endroit décide de l'allure du bouton, pour les trois
	--  situations : OK, CLAIM, et streak perdue (où refreshUI force OK).
	--  Avant, la couleur était écrite à trois endroits différents et
	--  ils finissaient toujours par diverger.
	local function paintOk()
		if claimMode then
			local n = #claimableList
			okText.Text            = (n > 1) and ("✓  CLAIM ALL   (" .. n .. ")") or "✓  CLAIM"
			okText.TextColor3      = Color3.fromRGB(255, 255, 255)
			okBtn.BackgroundColor3 = Color3.fromRGB(40, 175, 75)
			okStroke.Color         = Color3.fromRGB(150, 255, 180)
			okStroke.Transparency  = 0
			okStroke.Thickness     = 2.5
		else
			okText.Text            = "OK"
			okText.TextColor3      = Color3.fromRGB(238, 238, 242)
			okBtn.BackgroundColor3 = Color3.fromRGB(46, 46, 52)
			--  Contour BLANC franc : à 1,5 px et 35 % de transparence, le
			--  bouton se noyait dans le fond du panneau. Blanc pur, opaque
			--  et 2,5 px, il se détache sans avoir besoin d'un fond plus
			--  clair — et le gris du fond reste sombre, donc le contraste
			--  vient entièrement du contour.
			okStroke.Color         = Color3.fromRGB(255, 255, 255)
			okStroke.Transparency  = 0
			okStroke.Thickness     = 2.5
		end
	end

	--  On remplace updateClaimButton : `claimMode` et `okText` sont des
	--  upvalues, la réassignation est vue par refreshTrack qui l'appelle.
	updateClaimButton = function()
		if not okBtn then return end
		claimMode = #claimableList > 0
		paintOk()
	end

	-- ────────────────────────────────────────────────────────
	-- 4. BADGE TOPBAR : juste "Lost"
	-- ────────────────────────────────────────────────────────
	--  Le badge fait 65 px de large sur mobile : "Streak lost!" +
	--  "tap to recover" y rentraient en TextScaled minuscule. Un seul
	--  mot, en grand, sur toute la hauteur.
	--
	--  La géométrie normale est capturée au vol plutôt que lue au
	--  chargement : le bloc "LOOK NATIF TOPBAR", en fin de script,
	--  repositionne ces labels APRÈS nous. En capturant à la première
	--  bascule, on restaure toujours les bonnes valeurs, quel que soit
	--  l'ordre d'exécution.
	local badgeGeo = nil
	local function setBadgeLost(lost)
		if lost then
			if not badgeGeo then
				badgeGeo = { streakLabel.Position, streakLabel.Size, subLabel.Visible }
			end
			subLabel.Visible = false
			streakLabel.Position = UDim2.new(
				streakLabel.Position.X.Scale, streakLabel.Position.X.Offset, 0, 0)
			streakLabel.Size = UDim2.new(
				streakLabel.Size.X.Scale, streakLabel.Size.X.Offset, 1, 0)
			streakLabel.Text       = "Lost"
			streakLabel.TextColor3 = Color3.fromRGB(255, 90, 90)
		elseif badgeGeo then
			streakLabel.Position = badgeGeo[1]
			streakLabel.Size     = badgeGeo[2]
			subLabel.Visible     = badgeGeo[3]
			badgeGeo = nil
		end
	end

	-- ────────────────────────────────────────────────────────
	-- 5. BRANCHEMENT
	-- ────────────────────────────────────────────────────────
	--  refreshUI repeint OK « à la main » dans la branche streak perdue
	--  et écrit "Streak lost!" dans le badge. On le laisse faire, puis
	--  on repasse derrière : mode recover et mode normal partagent ainsi
	--  exactement le même bouton.
	local realRefreshUI = refreshUI
	refreshUI = function()
		realRefreshUI()

		local lost = player:GetAttribute("FlameCanRecover") == true
		if lost then
			local n = lostStreakValue()
			lostNum.Text     = tostring(n)
			lostNum.TextSize = (n >= 100) and f(18, 22) or f(22, 27)
		end
		lostWrap.Visible = lost

		setBadgeLost(lost)
		paintOk()
	end

	--  Si le serveur publie la streak perdue après coup, le badge se met
	--  à jour tout seul au lieu d'afficher un chiffre périmé.
	player.AttributeChanged:Connect(function(attr)
		if type(attr) == "string" and attr:sub(1, 5) == "Flame" and lostWrap.Visible then
			lostNum.Text = tostring(lostStreakValue())
		end
	end)

	-- ────────────────────────────────────────────────────────
	-- 6. REFLETS ANIMÉS
	-- ────────────────────────────────────────────────────────
	--  Une seule boucle pour les deux boutons, et elle ne tourne que
	--  quand le panneau est ouvert : rien ne s'anime en arrière-plan
	--  pendant que le joueur joue.
	task.spawn(function()
		while true do
			task.wait(2.6)
			if panel.Visible then
				local info = TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				if claimMode then
					okSheen.Offset = Vector2.new(-1.2, 0)
					TweenService:Create(okSheen, info, { Offset = Vector2.new(1.2, 0) }):Play()
				end
				if recoverBtn.Visible then
					recSheen.Offset = Vector2.new(-1.2, 0)
					TweenService:Create(recSheen, info, { Offset = Vector2.new(1.2, 0) }):Play()
				end
			end
		end
	end)

	paintOk()
	refreshUI()
