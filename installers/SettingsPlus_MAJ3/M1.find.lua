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