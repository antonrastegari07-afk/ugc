	-- [AdminText170] 💬 NOUVEAU LOOK DE LA BANNIÈRE, façon « pseudo : message »
	--   Une barre sombre qui s'efface en fondu à gauche et à droite (pas de contour,
	--   plus de reflet, de halo ni d'arc-en-ciel) : [photo ronde] Pseudo ☑ : message.
	--   • pseudo en TURQUOISE, message en BLANC, tout en FredokaOne, contour noir ;
	--   • la barre prend la LARGEUR DU TEXTE (plafonnée), et si le message est long
	--     il passe sur plusieurs lignes et la taille baisse jusqu'à tout montrer ;
	--   • le badge vérifié ☑ est collé à DROITE du pseudo si l'expéditeur est vérifié.
	--   Fondus, empilement, sons, confettis : inchangés. Une seule mesure à
	--   l'affichage, aucune boucle.
	local scale, h = Ban.metrics()
	local rbSpd    = U.num(MC.rainbowSpeed, 1.6)
	local b = { fade = {}, placed = false }
	local NAME_HEX = "#45E6D3"                               -- [AdminText170] turquoise du pseudo
	local NAME_C3  = Color3.fromRGB(69, 230, 211)
	local FONT_AT  = Enum.Font.FredokaOne

	-- [AdminText170] qui parle : le pseudo envoyé par le serveur, sinon le titre
	local senderId = math.floor(U.num(d.by, 0))
	local who = tostring(d.byName or "")
	if who == "" then who = tostring(d.title or "") end
	if who == "" then who = "ADMIN" end
	local verified = (d.byVerified == true)                  -- [AdminText170] envoyé par le serveur
	if senderId > 0 and not verified then
		local sp = Players:GetPlayerByUserId(senderId)
		verified = (sp ~= nil) and (sp.HasVerifiedBadge == true)
	end
	local text = tostring(d.text or "")

	-- [AdminText170] le texte est affiché en RichText : on neutralise < > & " '
	local function esc(s)
		return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
			:gsub("\"", "&quot;"):gsub("'", "&apos;"))
	end
	local badge = verified and (" " .. utf8.char(0xE000)) or ""

	-- [AdminText170] mesures : photo à gauche, texte à droite
	local showPfp = MC.pfpOn ~= false
	local ps   = showPfp and math.floor(h * math.clamp(U.num(MC.pfpSize, 0.78), 0.4, 1)) or 0
	local edge = math.floor(14 * scale)                      -- [AdminText170] marge dans le fondu gauche
	if not showPfp then edge = math.floor(30 * scale) end
	local padL = showPfp and (edge + ps + math.floor(10 * scale)) or edge
	local padR = math.floor(30 * scale)                      -- [AdminText170] le texte s'arrête avant le fondu droit
	local vp   = U.viewport()
	local maxW = vp.X * math.min(U.num(MC.widthScale, 0.62) + (U.isSmall() and 0.18 or 0), 0.95)
	local maxTextW = math.max(60, maxW - padL - padR)
	local plain = who .. (verified and "  " or "") .. " : " .. text
	local size = math.floor(math.max(U.num(MC.msgSize, 16) * scale, h * 0.30) + 0.5)
	local minSize = math.max(9, math.floor(11 * scale))
	local tw, th = maxTextW, h
	while true do
		local ok, sz = pcall(TextService.GetTextSize, TextService, plain, size, FONT_AT,
			Vector2.new(maxTextW, 10000))
		if not ok then tw, th = maxTextW, size break end
		tw, th = sz.X + (verified and size * 0.6 or 0), sz.Y
		if th <= h - math.floor(10 * scale) or size <= minSize then break end
		size = size - 1
	end
	local minW = padL + padR + math.floor(80 * scale)
	b.w = math.floor(math.clamp(padL + math.min(tw, maxTextW) + padR + 4, minW, math.max(minW, maxW)))

	local frame = U.new("Frame", {
		Name                   = "AABanner",
		AnchorPoint            = Vector2.new(0.5, 0),
		Size                   = UDim2.new(0, b.w, 0, h),
		Position               = UDim2.new(U.num(MC.posX, 0.5), 0, 0, -(h + 80)),
		BackgroundColor3       = U.c3(MC.bgColor, 14, 14, 20),
		BackgroundTransparency = math.clamp(U.num(MC.bgTrans, 0.28), 0.15, 0.6),
		BorderSizePixel        = 0,
		ZIndex                 = 10,
	}, screen)
	b.frame = frame
	U.corner(frame, math.min(U.num(MC.corner, 16), math.floor(h / 2)))
	b.fade[#b.fade + 1] = { o = frame, p = "BackgroundTransparency" }
	-- [AdminText170] fondu des DEUX côtés, comme la référence (aucun contour) :
	--   transparent au bord → couleur pleine sur ~40 px → transparent à l'autre bord.
	--   Le fondu de sortie (BackgroundTransparency → 1) marche toujours par-dessus.
	do
		local fw = math.clamp(math.floor(40 * scale) / math.max(1, b.w), 0.04, 0.22)
		U.new("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(fw * 0.5, 0.45),
				NumberSequenceKeypoint.new(fw, 0),
				NumberSequenceKeypoint.new(1 - fw, 0),
				NumberSequenceKeypoint.new(1 - fw * 0.5, 0.45),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, frame)
	end

	if showPfp then
		local hasIcon = (type(d.icon) == "string" and d.icon ~= "")
		--  L'avatar de l'expéditeur d'abord ; l'icône seulement sans expéditeur
		--  (ou si l'option « Use the event icon instead of the avatar » est cochée).
		local useIcon = hasIcon and ((MC.pfpPreferIcon == true) or senderId <= 0)
		local hold = U.new("Frame", {
			Size                   = UDim2.new(0, ps, 0, ps),
			Position               = UDim2.new(0, edge, 0.5, 0),
			AnchorPoint            = Vector2.new(0, 0.5),
			BackgroundColor3       = Color3.fromRGB(28, 28, 34),
			BackgroundTransparency = 0.2,
			BorderSizePixel        = 0,
			ZIndex                 = 12,
		}, frame)
		U.new("UICorner", { CornerRadius = UDim.new(1, 0) }, hold)
		local img = U.new("ImageLabel", {
			Size                   = UDim2.new(1, useIcon and -8 or 0, 1, useIcon and -8 or 0),
			Position               = UDim2.new(0, useIcon and 4 or 0, 0, useIcon and 4 or 0),
			BackgroundTransparency = 1,
			ScaleType              = useIcon and Enum.ScaleType.Fit or Enum.ScaleType.Stretch,
			Image                  = useIcon and d.icon or "",
			ZIndex                 = 13,
		}, hold)
		U.new("UICorner", { CornerRadius = UDim.new(1, 0) }, img)
		if not useIcon then
			Ban.thumb(senderId, function(url)
				if img and img.Parent then img.Image = url end
			end)
			--  Photo qui ne revient pas (Roblox lent) → l'icône plutôt qu'un rond vide.
			if hasIcon then
				task.delay(3, function()
					if img and img.Parent and img.Image == "" then
						img.Image     = d.icon
						img.ScaleType = Enum.ScaleType.Fit
					end
				end)
			end
		end
		b.fade[#b.fade + 1] = { o = img,  p = "ImageTransparency" }
		b.fade[#b.fade + 1] = { o = hold, p = "BackgroundTransparency" }
		if MC.pfpRing ~= false then
			-- [AdminText170] anneau turquoise (assorti au pseudo) ; arc-en-ciel seulement
			-- pour les messages de fête (cadeaux) ou si « Rainbow ring » + message arc-en-ciel
			local ring = U.new("UIStroke", {
				Color = NAME_C3, Thickness = math.max(1.5, 2 * scale), Transparency = 0,
			}, hold)
			if d.rainbow then Grad.add(ring, rbSpd * 1.3) end
			b.fade[#b.fade + 1] = { o = ring, p = "Transparency" }
		end
	end

	-- [AdminText170] UNE seule ligne de texte riche : pseudo turquoise, badge, « : », message blanc
	local msg = U.new("TextLabel", {
		BackgroundTransparency = 1,
		Position               = UDim2.new(0, padL, 0, 0),
		Size                   = UDim2.new(1, -(padL + padR), 1, 0),
		Font                   = FONT_AT,
		TextSize               = size,
		RichText               = true,
		TextColor3             = U.c3(MC.msgColor, 255, 255, 255),
		Text                   = string.format('<font color="%s">%s</font>%s : %s',
			NAME_HEX, esc(who), badge, esc(text)),
		TextXAlignment         = Enum.TextXAlignment.Left,
		TextYAlignment         = Enum.TextYAlignment.Center,
		TextWrapped            = true,
		TextTruncate           = Enum.TextTruncate.AtEnd,
		ZIndex                 = 13,
	}, frame)
	-- [AdminText170] contour noir franc comme sur la référence (sauf si l'admin l'a coupé : 1)
	if U.num(MC.msgStroke, 0.5) < 1 then
		local ms = U.new("UIStroke", {
			Color = Color3.fromRGB(0, 0, 0), Thickness = math.max(1.5, 2 * scale),
			Transparency = 0,
		}, msg)
		b.fade[#b.fade + 1] = { o = ms, p = "Transparency" }
	end
	if MC.msgRainbow then Grad.add(msg, rbSpd) end
	b.fade[#b.fade + 1] = { o = msg, p = "TextTransparency" }
