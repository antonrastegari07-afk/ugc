---------------------------------------------------------------------
-- 🔽 LISTES DÉROULANTES + 🎵 LECTEUR DE MUSIQUE  [SettingsPlus v1]
--    Même style que le choix de catégorie du Feedback, en mieux : icônes, petits
--    titres de groupe, ✓ sur le choix actuel, une seule liste ouverte à la fois,
--    la liste s'ouvre directement sur le choix actuel.
---------------------------------------------------------------------
local XS = {
	FONT = Enum.Font.FredokaOne,
	ACCENT = Color3.fromRGB(59, 130, 246), CARD = Color3.fromRGB(27, 29, 37),
	SUB = Color3.fromRGB(148, 152, 162), TXT = Color3.fromRGB(238, 240, 245), SOFT = Color3.fromRGB(147, 197, 253),
}
do
	local ok, mod = pcall(function() return require(ReplicatedStorage:WaitForChild("SettingsExtras", 10)) end)
	if ok and type(mod) == "table" then XS.Extras = mod end
end
-- options : table · fonction · nom d'une liste de SettingsExtras (ex. "skyOptions")
function XS.options(item)
	local o = item.options
	if type(o) == "string" then o = XS.Extras and XS.Extras[o] end
	if type(o) == "function" then
		local ok, r = pcall(o)
		return (ok and type(r) == "table") and r or {}
	end
	return type(o) == "table" and o or {}
end
function XS.nameOf(item, v)
	for _, o in ipairs(XS.options(item)) do
		if not o.header and o.value == v then return o.name, o.icon end
	end
	return nil
end
-- icône : image (rbxassetid://) ou emoji
function XS.icon(parent, ic, size, x)
	if type(ic) ~= "string" or ic == "" then return nil end
	local p = { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, x, 0.5, 0), Size = UDim2.fromOffset(size, size) }
	if ic:find("rbxasset", 1, true) then
		p.Image, p.ScaleType = ic, Enum.ScaleType.Fit
		return new("ImageLabel", p, parent)
	end
	p.Text, p.TextSize, p.Font, p.TextColor3 = ic, size - 4, Enum.Font.GothamMedium, Color3.new(1, 1, 1)
	return new("TextLabel", p, parent)
end

-- cfg = { options = fn, get = fn, pick = fn(value), placeholder = "..." }
function XS.dropdown(parent, order, cfg)
	local S = IS_TOUCH
	local ROW = S and 38 or 42
	local box = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = XS.CARD, BackgroundTransparency = 0.15, BorderSizePixel = 0,
		ClipsDescendants = true, LayoutOrder = order }, parent)
	corner(box, 12)
	local boxStroke = new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5, Transparency = 1 }, box)
	pad(box, 4, 4, 4, 4)
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, box)
	local bar = new("TextButton", { Size = UDim2.new(1, 0, 0, S and 40 or 46), BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.96, BorderSizePixel = 0, AutoButtonColor = false, Text = "", LayoutOrder = 1 }, box)
	corner(bar, 9)
	new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5, Transparency = 0.45 }, bar)
	local iconBox = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0, 30, 1, 0),
		Position = UDim2.fromOffset(10, 0) }, bar)
	local lbl = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -56, 1, 0), Font = XS.FONT, TextSize = S and 14 or 16, TextColor3 = XS.TXT,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "" }, bar)
	local arrow = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(18, 14), BackgroundTransparency = 1, Rotation = 180 }, bar)
	for _, a in ipairs({ { 45, -3.5 }, { -45, 3.5 } }) do
		local b = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, a[2], 0.5, -1),
			Size = UDim2.fromOffset(10, 2), Rotation = a[1], BackgroundColor3 = XS.SUB, BorderSizePixel = 0 }, arrow)
		new("UICorner", { CornerRadius = UDim.new(1, 0) }, b)
	end
	local rows = new("ScrollingFrame", { Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.new(1, 1, 1), ScrollBarImageTransparency = 0.4,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false, Selectable = false, LayoutOrder = 2 }, box)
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
		XS.icon(iconBox, ic, 24, 0)
		lbl.Position = UDim2.fromOffset(ic and 42 or 14, 0)
		lbl.Size = UDim2.new(1, ic and -84 or -56, 1, 0)
	end
	local function clear()
		for _, c in ipairs(rows:GetChildren()) do
			if not c:IsA("UIListLayout") then c:Destroy() end
		end
	end
	function D.build()
		clear()
		local cur, h, sel = cfg.get(), 0, nil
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
		boxStroke.Transparency = v and 0.6 or 1
		tween(arrow, 0.18, { Rotation = v and 0 or 180 }, Enum.EasingStyle.Quad)
	end
	bar.Activated:Connect(function() D.setOpen(not D.open) end)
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

-- 🎵 Lecteur (type = "music") : piloté par _G.MusicCtl (script « music » du Music Player)
function XS.music(parent, item, order)
	local f = card(parent, order)
	local col = cardText(f, item, 0)
	local M = { dragging = false }
	local function ctl() local c = _G.MusicCtl return type(c) == "table" and c or nil end
	local function fmt(t)
		t = math.max(0, math.floor(tonumber(t) or 0))
		return string.format("%d:%02d", t // 60, t % 60)
	end
	M.name = title(col, { Text = "Loading music...", TextSize = 18, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 2,
		TextTruncate = Enum.TextTruncate.AtEnd })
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
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1, LayoutOrder = 5 }, col)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder }, row)
	local W = UDim2.new(0.25, -5, 1, 0)
	local prevB = button3D(row, "◀◀", COL.grey, W, 17, 1)
	local playB, playL = button3D(row, "II", COL.blue, W, 19, 2)
	local nextB = button3D(row, "▶▶", COL.grey, W, 17, 3)
	local shufB, _, _, shufG, shufE = button3D(row, "SHUFFLE", COL.grey, W, 14, 4)
	M.dd = XS.dropdown(col, 6, {
		placeholder = "Choose a song",
		options = function()
			local c, out = ctl(), {}
			if c then
				for i, nm in ipairs(c.list()) do table.insert(out, { value = i, name = nm, icon = "🎵" }) end
			end
			return out
		end,
		get = function() local c = ctl() return c and c.index() or nil end,
		pick = function(v) local c = ctl() if c then c.play(v) end end,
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
		local nm = c.name()
		M.name.Text = (nm ~= "" and nm) or "..."
		playL.Text = c.paused() and "▶" or "II"
		recolor(shufG, shufE, c.shuffle() and COL.green or COL.grey)
		M.dd.paintBar()
		if M.dd.open then M.dd.build() end
		paint()
	end
	prevB.Activated:Connect(function() local c = ctl() if c then c.prev() end end)
	playB.Activated:Connect(function() local c = ctl() if c then c.toggle() end end)
	nextB.Activated:Connect(function() local c = ctl() if c then c.next() end end)
	shufB.Activated:Connect(function() local c = ctl() if c then c.setShuffle(not c.shuffle()) end end)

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
	task.spawn(function()
		local t0 = os.clock()
		while not ctl() and os.clock() - t0 < 60 do task.wait(0.5) end
		local c = ctl()
		if not c then M.name.Text = "Music player unavailable" return end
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

---------------------------------------------------------------------
-- 📋 LA LISTE (une section par catégorie)
