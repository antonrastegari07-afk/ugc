-- 🔽 [SettingsPlus v2] LISTE DÉROULANTE = un bouton 3D (socle + face qui s'enfonce, comme les
--    autres boutons) MAIS gris ardoise, avec une « poche » sombre et une flèche ▼ à droite :
--    on voit que c'est cliquable ET que c'est une liste.
-- cfg = { options = fn, get = fn, pick = fn(value), placeholder = "...",
--         size = UDim2 (taille de la barre), listParent = Frame, listOrder = n (liste ailleurs),
--         compact = true (petite barre) }
XS.FACE1, XS.FACE2, XS.EDGE = Color3.fromRGB(64, 70, 88), Color3.fromRGB(40, 44, 58), Color3.fromRGB(20, 22, 30)
function XS.dropdown(parent, order, cfg)
	local S = IS_TOUCH
	local ROW = S and 38 or 42
	local DEPTH = 4
	local holder, listHost, listOrder = parent, cfg.listParent, cfg.listOrder
	if not listHost then
		holder = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, LayoutOrder = order }, parent)
		new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, holder)
		listHost, listOrder = holder, 2
	end
	local slot = new("Frame", { Size = cfg.size or UDim2.new(1, 0, 0, S and 46 or 50), BackgroundTransparency = 1,
		LayoutOrder = cfg.listParent and order or 1 }, holder)
	local edge = new("Frame", { Size = UDim2.new(1, 0, 1, -DEPTH), Position = UDim2.fromOffset(0, DEPTH),
		BackgroundColor3 = XS.EDGE, BorderSizePixel = 0 }, slot)
	corner(edge, 10)
	local bar = new("TextButton", { Size = UDim2.new(1, 0, 1, -DEPTH), BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0, AutoButtonColor = false, Text = "", ZIndex = 2 }, slot)
	corner(bar, 10)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(XS.FACE1, XS.FACE2) }, bar)
	local ring = new("UIStroke", { Color = XS.ACCENT, Thickness = 2, Transparency = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, bar)
	local P = cfg.compact and (S and 26 or 28) or (S and 30 or 34)
	local pocket = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0),
		Size = UDim2.new(0, P, 1, -10), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55,
		BorderSizePixel = 0 }, bar)
	corner(pocket, 7)
	local arrow = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(16, 12), BackgroundTransparency = 1 }, pocket)
	for _, a in ipairs({ { 45, -3 }, { -45, 3 } }) do   -- ▼
		local b = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, a[2], 0.5, 0),
			Size = UDim2.fromOffset(9, 3), Rotation = a[1], BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, arrow)
		new("UICorner", { CornerRadius = UDim.new(1, 0) }, b)
	end
	local IC = cfg.compact and 20 or 24
	local iconBox = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0, IC, 1, 0),
		Position = UDim2.fromOffset(cfg.compact and 8 or 10, 0) }, bar)
	local lbl = new("TextLabel", { BackgroundTransparency = 1, Font = XS.FONT,
		TextSize = cfg.compact and (S and 13 or 15) or (S and 15 or 17), TextColor3 = XS.TXT,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "" }, bar)
	local function press(down) bar.Position = UDim2.fromOffset(0, down and DEPTH or 0) end
	bar.MouseButton1Down:Connect(function() press(true) end)
	bar.MouseButton1Up:Connect(function() press(false) end)
	bar.MouseLeave:Connect(function() press(false) end)
	if not S then
		bar.MouseEnter:Connect(function() pocket.BackgroundTransparency = 0.35 end)
		bar.MouseLeave:Connect(function() pocket.BackgroundTransparency = 0.55 end)
	end

	local rows = new("ScrollingFrame", { Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = XS.CARD,
		BackgroundTransparency = 0.05, BorderSizePixel = 0,
		ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.new(1, 1, 1), ScrollBarImageTransparency = 0.4,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false, Selectable = false, LayoutOrder = listOrder }, listHost)
	corner(rows, 10)
	new("UIStroke", { Color = XS.ACCENT, Thickness = 1.5, Transparency = 0.45 }, rows)
	pad(rows, 4, 4, 4, 4)
	new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, rows)

	local D = { open = false }
	function D.paintBar()
		local v = cfg.get()
		local name, ic
		for _, o in ipairs(cfg.options()) do
			if not o.header and o.value ~= nil and o.value == v then name, ic = o.name, o.icon break end
		end
		lbl.Text = name or cfg.placeholder or "Select..."
		lbl.TextColor3 = name and XS.TXT or XS.SUB
		iconBox:ClearAllChildren()
		XS.icon(iconBox, ic, IC, 0)
		local x = ic and ((cfg.compact and 8 or 10) + IC + 8) or 12
		lbl.Position = UDim2.fromOffset(x, 0)
		lbl.Size = UDim2.new(1, -(x + P + 12), 1, 0)
	end
	local function clear()
		for _, c in ipairs(rows:GetChildren()) do
			if c:IsA("GuiObject") then c:Destroy() end
		end
	end
	function D.build()
		clear()
		local cur, h, sel = cfg.get(), 8, nil
		for i, o in ipairs(cfg.options()) do
			if o.header then
				local hl = new("TextLabel", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1,
					Text = string.upper(o.header), Font = XS.FONT, TextSize = S and 11 or 12, TextColor3 = XS.SOFT,
					TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom, LayoutOrder = i }, rows)
				pad(hl, 0, 2, 12, 0)
				h += 26
			else
				local on = (o.value == cur)
				local row = new("TextButton", { Size = UDim2.new(1, -4, 0, ROW), BackgroundColor3 = XS.ACCENT,
					BackgroundTransparency = on and 0.25 or 1, BorderSizePixel = 0, AutoButtonColor = false,
					Text = "", LayoutOrder = i }, rows)
				corner(row, 8)
				XS.icon(row, o.icon, 22, 12)
				local x = o.icon and 42 or 14
				new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(x, 0),
					Size = UDim2.new(1, -(x + 34), 1, 0), Font = XS.FONT, TextSize = S and 13 or 15,
					TextColor3 = on and XS.TXT or XS.SUB, TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd, Text = tostring(o.name) }, row)
				if on then
					sel = row
					new("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(20, 20), Text = "✓",
						Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = XS.TXT }, row)
				elseif not S then
					row.MouseEnter:Connect(function() row.BackgroundTransparency = 0.78 end)
					row.MouseLeave:Connect(function() row.BackgroundTransparency = 1 end)
				end
				row.Activated:Connect(function()
					D.setOpen(false)
					cfg.pick(o.value, o)
				end)
				h += ROW + 2
			end
		end
		rows.Size = UDim2.new(1, 0, 0, math.min(h, S and 200 or 250))
		if sel then   -- la liste s'ouvre sur le choix actuel
			task.defer(function()
				if not sel.Parent then return end
				local y = sel.AbsolutePosition.Y - rows.AbsolutePosition.Y + rows.CanvasPosition.Y
				rows.CanvasPosition = Vector2.new(0, math.max(0, y - ROW))
			end)
		end
	end
	function D.setOpen(v)
		if v and XS.openDD and XS.openDD ~= D then XS.openDD.setOpen(false) end
		D.open = v
		if v then XS.openDD = D; D.build()
		else
			if XS.openDD == D then XS.openDD = nil end
			clear()   -- fermée : aucune ligne gardée en mémoire
		end
		rows.Visible = v
		ring.Transparency = v and 0.15 or 1
		tween(arrow, 0.18, { Rotation = v and 180 or 0 }, Enum.EasingStyle.Quad)
	end
	bar.Activated:Connect(function()
		task.delay(0.08, function() press(false) end)
		D.setOpen(not D.open)
	end)
	D.paintBar()
	return D
end

-- Réglage en liste déroulante (type = "dropdown")
function XS.buildDropdown(parent, item, order)
	local f = card(parent, order)
	local col = cardText(f, item, 0)
	local D = XS.dropdown(col, 3, {
		placeholder = item.placeholder,
		options = function() return XS.options(item) end,
		get = function() return get(item.key) end,
		pick = function(v)
			if not loaded then return end
			setValue(item.key, v, true)
		end,
	})
	if item.desc then
		text(col, { Text = item.desc, TextSize = 13, TextColor3 = T.Sub, Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 4 })
	end
	watch(item.key, function()
		D.paintBar()
		if D.open then D.build() end
	end)
	return f
end

-- 🎵 Lecteur (type = "music") : UN seul cadre, simple.
--    1) la musique en cours = une liste : clique dessus pour en choisir une autre
--    2) barre de position (clic ou glisser)
--    3) ◀◀  II  ▶▶  + la liste des styles (Christmas / Chill) à la place de SHUFFLE
--    Piloté par _G.MusicCtl (script « music » du Music Player). Le style = item.key.
function XS.music(parent, item, order)
	local f = card(parent, order)
	local col = cardText(f, { label = item.title or item.label }, 0)
	local M = { dragging = false }
	local function ctl() local c = _G.MusicCtl return type(c) == "table" and c or nil end
	local function fmt(t)
		t = math.max(0, math.floor(tonumber(t) or 0))
		return string.format("%d:%02d", t // 60, t % 60)
	end
	M.songCfg = {
		placeholder = "Loading music...",
		options = function()
			local c, out = ctl(), {}
			if c then
				for i, nm in ipairs(c.list()) do table.insert(out, { value = i, name = nm, icon = "🎵" }) end
			end
			return out
		end,
		get = function() local c = ctl() return c and c.index() or nil end,
		pick = function(v) local c = ctl() if c then c.play(v) end end,
	}
	M.song = XS.dropdown(col, 2, M.songCfg)
	local seek = new("TextButton", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Text = "",
		AutoButtonColor = false, Selectable = false, LayoutOrder = 3 }, col)
	local track = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = SWITCH_OFF, BorderSizePixel = 0 }, seek)
	corner(track, 3)
	M.fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = COL.green[1], BorderSizePixel = 0 }, track)
	corner(M.fill, 3)
	M.knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2 }, track)
	corner(M.knob, 8)
	local times = new("Frame", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = 4 }, col)
	M.cur = text(times, { Text = "0:00", TextSize = 13, TextColor3 = T.Sub, Size = UDim2.fromScale(0.5, 1), TextWrapped = false })
	M.len = text(times, { Text = "0:00", TextSize = 13, TextColor3 = T.Sub, Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromScale(0.5, 1), TextXAlignment = Enum.TextXAlignment.Right, TextWrapped = false })
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, IS_TOUCH and 46 or 50), BackgroundTransparency = 1, LayoutOrder = 5 }, col)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Top }, row)
	local W = UDim2.new(0.16, -4, 1, 0)
	local prevB = button3D(row, "◀◀", COL.grey, W, 17, 1)
	local playB, playL = button3D(row, "II", COL.blue, W, 19, 2)
	local nextB = button3D(row, "▶▶", COL.grey, W, 17, 3)
	M.style = XS.dropdown(row, 4, {   -- 🎄 / 🎵 style : la liste s'ouvre en dessous, sur toute la largeur
		size = UDim2.new(0.52, -6, 1, 0), listParent = col, listOrder = 6, compact = true,
		options = function() return XS.options(item) end,
		get = function() return get(item.key) end,
		pick = function(v)
			if not loaded then return end
			setValue(item.key, v, true)
		end,
	})
	M.note = text(col, { Text = "Music is off: turn on \"Music\" above to hear it.", TextSize = 13, TextColor3 = WARN,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 7, Visible = false })

	local function paint()
		local c = ctl()
		if not c then return end
		local pos, len = c.position(), c.length()
		if not M.dragging then
			local a = (len > 0) and math.clamp(pos / len, 0, 1) or 0
			M.fill.Size = UDim2.fromScale(a, 1)
			M.knob.Position = UDim2.new(a, 0, 0.5, 0)
			M.cur.Text = fmt(pos)
		end
		M.len.Text = fmt(len)
	end
	local function full()
		M.note.Visible = get("SettingMusicEnabled") == false
		local c = ctl()
		if not c then return end
		playL.Text = c.paused() and "▶" or "II"
		M.song.paintBar()
		if M.song.open then M.song.build() end
		paint()
	end
	prevB.Activated:Connect(function() local c = ctl() if c then c.prev() end end)
	playB.Activated:Connect(function() local c = ctl() if c then c.toggle() end end)
	nextB.Activated:Connect(function() local c = ctl() if c then c.next() end end)

	-- ⏩ Barre de position : clic ou glisser (la liste ne défile pas pendant le glisser)
	local function at(x)
		local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		M.fill.Size = UDim2.fromScale(a, 1)
		M.knob.Position = UDim2.new(a, 0, 0.5, 0)
		local c = ctl()
		if c then M.cur.Text = fmt(a * c.length()) end
		return a
	end
	seek.InputBegan:Connect(function(input)
		if not isPointer(input) then return end
		M.dragging = true
		list.ScrollingEnabled = false
		at(input.Position.X)
	end)
	UserInputService.InputChanged:Connect(function(input)
		if M.dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			at(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if not M.dragging or not isPointer(input) then return end
		M.dragging = false
		list.ScrollingEnabled = true
		local a = at(input.Position.X)
		local c = ctl()
		if c then c.seek(a * c.length()) end
	end)

	watch("SettingMusicEnabled", full)
	watch(item.key, function()
		M.style.paintBar()
		if M.style.open then M.style.build() end
	end)
	task.spawn(function()
		local t0 = os.clock()
		while not ctl() and os.clock() - t0 < 60 do task.wait(0.5) end
		local c = ctl()
		if not c then
			M.songCfg.placeholder = "Music player unavailable"
			M.song.paintBar()
			return
		end
		c.Changed:Connect(full)
		full()
		-- temps qui avance : seulement quand le panneau est ouvert (rien sinon)
		while true do
			task.wait(0.5)
			if panelOpen and gui.Enabled then paint() end
		end
	end)
	return f
end