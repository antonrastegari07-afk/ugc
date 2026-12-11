	local scale, h = Ban.metrics()
	local corner   = U.num(MC.corner, 16)
	local rbSpd    = U.num(MC.rainbowSpeed, 1.6)
	local b = { fade = {}, placed = false }

	local frame = U.new("Frame", {
		Name                   = "AABanner",
		AnchorPoint            = Vector2.new(0.5, 0),
		Size                   = UDim2.new(0.62, 0, 0, h),
		Position               = UDim2.new(U.num(MC.posX, 0.5), 0, 0, -(h + 80)),
		BackgroundColor3       = U.c3(MC.bgColor, 14, 14, 20),
		BackgroundTransparency = U.num(MC.bgTrans, 0.28),
		BorderSizePixel        = 0,
		ZIndex                 = 10,
	}, screen)
	b.frame = frame
	U.corner(frame, corner)
	b.fade[#b.fade + 1] = { o = frame, p = "BackgroundTransparency" }

	if MC.bgGradient then
		U.new("UIGradient", {
			Color = ColorSequence.new(U.c3(MC.bgColor, 14, 14, 20),
				U.c3(MC.bgColor2, 40, 26, 60)),
			Rotation = 25,
		}, frame)
	end

	if MC.glowOn then
		local glow = U.new("ImageLabel", {
			BackgroundTransparency = 1,
			Image                  = SHADOW_IMG,
			ImageColor3            = U.c3(MC.strokeColor, 255, 190, 70),
			ImageTransparency      = 0.72,
			ScaleType              = Enum.ScaleType.Slice,
			SliceCenter            = Rect.new(24, 24, 276, 276),
			Size                   = UDim2.new(1, 34, 1, 34),
			Position               = UDim2.new(0, -17, 0, -17),
			ZIndex                 = 9,
		}, frame)
		b.fade[#b.fade + 1] = { o = glow, p = "ImageTransparency" }
	end

	if MC.strokeOn and U.num(MC.strokeWidth, 1.6) > 0 then
		local st = U.new("UIStroke", {
			Color           = U.c3(MC.strokeColor, 255, 190, 70),
			Thickness       = U.num(MC.strokeWidth, 1.6),
			Transparency    = 0.05,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, frame)
		if MC.strokeRainbow or d.rainbow then Grad.add(st, rbSpd) end
		b.fade[#b.fade + 1] = { o = st, p = "Transparency" }
	end

	if MC.shimmer then
		local sh = U.new("Frame", {
			Size                   = UDim2.new(1, 0, 1, 0),
			BackgroundColor3       = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel        = 0,
			ZIndex                 = 11,
		}, frame)
		U.corner(sh, corner)
		Grad.shimmer(sh, 0.45)
	end

	local padL = 10
	local senderId = math.floor(U.num(d.by, 0))
	if MC.pfpOn then
		local hasIcon = (type(d.icon) == "string" and d.icon ~= "")
		--  ⚠️ L'AVATAR D'ABORD. Avant, la condition testait `d.icon` en
		--     premier — et comme le serveur envoie toujours une icône pour un
		--     cadeau, ta tête ne pouvait jamais gagner.
		local useIcon = hasIcon and ((MC.pfpPreferIcon == true) or senderId <= 0)

		local ps = h * math.clamp(U.num(MC.pfpSize, 0.78), 0.4, 1)
		local hold = U.new("Frame", {
			Size                   = UDim2.new(0, ps, 0, ps),
			Position               = UDim2.new(0, 10, 0.5, 0),
			AnchorPoint            = Vector2.new(0, 0.5),
			BackgroundColor3       = Color3.fromRGB(30, 30, 38),
			BackgroundTransparency = 0.25,
			BorderSizePixel        = 0,
			ZIndex                 = 12,
		}, frame)
		U.new("UICorner", {
			CornerRadius = (MC.pfpRound and not useIcon) and UDim.new(1, 0) or UDim.new(0, 8),
		}, hold)

		local img = U.new("ImageLabel", {
			Size                   = UDim2.new(1, useIcon and -6 or 0, 1, useIcon and -6 or 0),
			Position               = UDim2.new(0, useIcon and 3 or 0, 0, useIcon and 3 or 0),
			BackgroundTransparency = 1,
			ScaleType              = useIcon and Enum.ScaleType.Fit or Enum.ScaleType.Stretch,
			Image                  = useIcon and d.icon or "",
			ZIndex                 = 13,
		}, hold)

		if not useIcon then
			U.new("UICorner", { CornerRadius = MC.pfpRound and UDim.new(1, 0) or UDim.new(0, 8) }, img)
			Ban.thumb(senderId, function(url)
				if img and img.Parent then img.Image = url end
			end)
			--  Si la photo ne revient pas (Roblox lent, joueur inconnu), on
			--  retombe sur l'icône plutôt que de laisser un rond vide.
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

		if MC.pfpRing then
			local ring = U.new("UIStroke", {
				Color = U.c3(MC.pfpRingColor, 255, 200, 70), Thickness = 2, Transparency = 0,
			}, hold)
			if MC.pfpRingRainbow or d.rainbow then Grad.add(ring, rbSpd * 1.3) end
			b.fade[#b.fade + 1] = { o = ring, p = "Transparency" }
		end
		padL = ps + 20
	end

	local txtHold = U.new("Frame", {
		BackgroundTransparency = 1,
		Position               = UDim2.new(0, padL, 0, 6),
		Size                   = UDim2.new(1, -(padL + 14), 1, -12),
		ZIndex                 = 12,
	}, frame)

	local titleOn = MC.titleOn ~= false
	local tSize   = U.num(MC.titleSize, 13) * scale
	local mSize   = U.num(MC.msgSize, 16) * scale

	if titleOn then
		local lt = U.new("TextLabel", {
			BackgroundTransparency = 1,
			Size                   = UDim2.new(1, 0, 0, tSize + 2),
			Font                   = Enum.Font.GothamBold,
			TextSize               = tSize,
			TextXAlignment         = Enum.TextXAlignment.Left,
			TextColor3             = U.c3(MC.titleColor, 255, 205, 70),
			Text                   = tostring(d.title or MC.titleText or "OWNER"),
			TextTruncate           = Enum.TextTruncate.AtEnd,
			ZIndex                 = 13,
		}, txtHold)
		if MC.titleRainbow or d.rainbow then Grad.add(lt, rbSpd) end
		b.fade[#b.fade + 1] = { o = lt, p = "TextTransparency" }
	end

	local msg = U.new("TextLabel", {
		BackgroundTransparency = 1,
		Position               = UDim2.new(0, 0, 0, titleOn and (tSize + 4) or 0),
		Size                   = UDim2.new(1, 0, 1, titleOn and -(tSize + 4) or 0),
		Font                   = (MC.msgBold ~= false) and Enum.Font.GothamBold or Enum.Font.Gotham,
		TextSize               = mSize,
		TextColor3             = U.c3(MC.msgColor, 255, 255, 255),
		Text                   = tostring(d.text or ""),
		TextXAlignment         = Enum.TextXAlignment.Left,
		TextYAlignment         = Enum.TextYAlignment.Center,
		TextWrapped            = (MC.msgWrap ~= false),
		TextTruncate           = Enum.TextTruncate.AtEnd,
		ZIndex                 = 13,
	}, txtHold)
	if U.num(MC.msgStroke, 0.5) < 1 then
		local ms = U.new("UIStroke", {
			Color = Color3.fromRGB(0, 0, 0), Thickness = 1.4,
			Transparency = U.num(MC.msgStroke, 0.5),
		}, msg)
		b.fade[#b.fade + 1] = { o = ms, p = "Transparency" }
	end
	if MC.msgRainbow or d.rainbow then Grad.add(msg, rbSpd) end
	b.fade[#b.fade + 1] = { o = msg, p = "TextTransparency" }
