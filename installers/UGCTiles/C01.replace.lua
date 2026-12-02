	-- 🎽 UGC RÉCUPÉRÉS — [UGCTiles v1] même look que la fiche joueur : petites tuiles.
	--    Survol (PC) ou toucher (mobile) : l'image s'assombrit et les infos s'écrivent en blanc.
	--    Les infos détaillées (temps de jeu, multiplicateur…) existent pour les UGC récupérées
	--    APRÈS l'installation ; les anciennes affichent seulement ce qui était déjà enregistré.
	do
		local n = profile.ugcCount or 0
		local items = profile.ugcItems or {}
		local PINK = Color3.fromRGB(255, 150, 220)
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 0, 0)
		card.AutomaticSize = Enum.AutomaticSize.Y
		card.BackgroundColor3 = C.BG_DARK
		card.BorderSizePixel = 0
		card.LayoutOrder = 10
		card.ZIndex = 12
		card.Parent = body
		corner(card, 10) ; stroke(card, n > 0 and PINK or C.BORDER_SUBTLE, 1)
		local pad = Instance.new("UIPadding")
		pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
		pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
		pad.Parent = card
		local ll = Instance.new("UIListLayout") ; ll.Padding = UDim.new(0, 6) ; ll.SortOrder = Enum.SortOrder.LayoutOrder ; ll.Parent = card

		local function line(order, text, color, size)
			local l = label(card, { text = text, size = UDim2.new(1, 0, 0, size or (IS_MOBILE and 14 or 17)),
				xAlign = Enum.TextXAlignment.Left, color = color or C.TEXT_GREY,
				textSize = size and (size - 3) or (IS_MOBILE and 10 or 12), truncate = true, zIndex = 13 })
			l.LayoutOrder = order
			return l
		end
		line(1, string.format("🎽 UGC REDEEMED  ·  %d", n), n > 0 and PINK or C.TEXT_DIM, IS_MOBILE and 18 or 22)

		-- 📊 chiffres du joueur (calculés sur ce qui est affiché)
		local function span(sec)
			sec = math.max(0, sec or 0)
			if sec >= 86400 then return string.format("%.1f j", sec / 86400) end
			if sec >= 3600 then return string.format("%.1f h", sec / 3600) end
			return math.floor(sec / 60) .. " min"
		end
		local parts = { "💎 " .. fmtNum(profile.ugcSpent or 0) .. " dépensés" }
		if (profile.ugcFree or 0) > 0 then table.insert(parts, "🎁 " .. profile.ugcFree .. " gratuits") end
		if #items >= 2 and items[1].t and items[#items].t then
			table.insert(parts, "📅 1 UGC / " .. span((items[1].t - items[#items].t) / (#items - 1)))
		end
		do  -- temps de JEU moyen par UGC (si le temps de jeu a été enregistré)
			local first, last, k = nil, nil, 0
			for _, it in ipairs(items) do
				if tonumber(it.pt) then k += 1 ; last = last or it ; first = it end
			end
			if k >= 2 then
				table.insert(parts, "⏱️ 1 UGC / " .. span((last.pt - first.pt) / (k - 1)) .. " de jeu")
			elseif k == 1 and n > 0 then
				table.insert(parts, "⏱️ " .. span(last.pt / math.max(1, n)) .. " de jeu / UGC")
			end
		end
		line(2, table.concat(parts, "  ·  "))
		if n == 0 then line(3, "Aucune UGC récupérée", C.TEXT_DIM) end

		-- 🧱 grille de tuiles
		local perRow = IS_MOBILE and 4 or 6
		local grid = Instance.new("Frame")
		grid.Size = UDim2.new(1, 0, 0, 0)
		grid.AutomaticSize = Enum.AutomaticSize.Y
		grid.BackgroundTransparency = 1
		grid.LayoutOrder = 4
		grid.ZIndex = 12
		grid.Parent = card
		local gl = Instance.new("UIGridLayout")
		local inner = panelSize().X.Offset - PAD * 2 - 16
		local gap = 6
		local cw = math.floor((inner - gap * (perRow - 1)) / perRow)
		gl.CellSize = UDim2.new(0, cw, 0, math.floor(cw * 1.25))
		gl.CellPadding = UDim2.new(0, gap, 0, gap)
		gl.SortOrder = Enum.SortOrder.LayoutOrder
		gl.Parent = grid

		local openOv = nil
		local function showOv(ov, on)
			if on and openOv and openOv ~= ov and openOv.Parent then openOv.Visible = false end
			ov.Visible = on
			openOv = on and ov or (openOv ~= ov and openOv or nil)
		end
		local function dateText(t)
			if not t then return "?" end
			return os.date("%d/%m %H:%M", t) .. " · " .. fmtAgo(t)
		end
		local tiles = {}
		for i, it in ipairs(items) do
			local prev = items[i + 1]   -- la liste est du plus récent au plus ancien
			local rank = n - (i - 1)
			local b = Instance.new("TextButton")
			b.Text = ""
			b.AutoButtonColor = false
			b.BackgroundColor3 = C.BG_ITEM
			b.BorderSizePixel = 0
			b.LayoutOrder = i
			b.ZIndex = 13
			b.Parent = grid
			corner(b, 8) ; stroke(b, it.f and C.GREEN or C.BORDER_SUBTLE, 1)
			local im = Instance.new("ImageLabel")
			im.BackgroundTransparency = 1
			im.Size = UDim2.new(1, -8, 1, -22)
			im.Position = UDim2.new(0, 4, 0, 4)
			im.ScaleType = Enum.ScaleType.Fit
			im.Image = (function(v) v = tostring(v); return v:find("://") and v or ("rbxassetid://" .. v) end)(it.ai or it.a)
			im.ZIndex = 14
			im.Parent = b
			label(b, { text = tostring(it.an or "?"), size = UDim2.new(1, -6, 0, 16), position = UDim2.new(0, 3, 1, -18),
				color = C.TEXT_WHITE, textSize = IS_MOBILE and 9 or 10, truncate = true, zIndex = 14 })
			label(b, { text = "#" .. rank, size = UDim2.new(0, 34, 0, 14), position = UDim2.new(0, 3, 0, 2),
				xAlign = Enum.TextXAlignment.Left, color = C.TEXT_GREY, textSize = IS_MOBILE and 9 or 10, zIndex = 15 })
			-- calque d'infos (caché tant qu'on ne survole / touche pas)
			local ov = Instance.new("Frame")
			ov.Size = UDim2.fromScale(1, 1)
			ov.BackgroundColor3 = Color3.new(0, 0, 0)
			ov.BackgroundTransparency = 0.3
			ov.BorderSizePixel = 0
			ov.Visible = false
			ov.ZIndex = 16
			ov.Parent = b
			corner(ov, 8)
			local info = {}
			table.insert(info, "<b>#" .. rank .. "</b> " .. esc(tostring(it.an or "?")))
			table.insert(info, dateText(it.t))
			table.insert(info, (it.f and "🎁 GRATUIT" or ("💎 " .. fmtNum(it.p or 0)))
				.. ((it.rbx and " · 💳 R$") or "") .. " · " .. ((SRC_LABEL and SRC_LABEL[tostring(it.s)]) or tostring(it.s)))
			if tonumber(it.pt) then table.insert(info, "⏱️ " .. fmtTime(it.pt) .. " de jeu") end
			if prev and it.t and prev.t then
				local g = "↔️ " .. span(it.t - prev.t) .. " après la #" .. (rank - 1)
				if tonumber(it.pt) and tonumber(prev.pt) then g = g .. " (" .. span(it.pt - prev.pt) .. " de jeu)" end
				table.insert(info, g)
			end
			if tonumber(it.mu) then table.insert(info, string.format("⚡ x%.2f", it.mu)) end
			local il = label(ov, { text = table.concat(info, "\n"), size = UDim2.new(1, -6, 1, -6),
				position = UDim2.new(0, 3, 0, 3), xAlign = Enum.TextXAlignment.Left, yAlign = Enum.TextYAlignment.Top,
				color = Color3.new(1, 1, 1), wrapped = true, richText = true, zIndex = 17 })
			il.TextScaled = true
			local tsc = Instance.new("UITextSizeConstraint") ; tsc.MaxTextSize = IS_MOBILE and 10 or 12 ; tsc.MinTextSize = 6 ; tsc.Parent = il
			if IS_MOBILE then
				b.Activated:Connect(function() showOv(ov, not ov.Visible) end)   -- toucher = afficher / cacher
			else
				b.MouseEnter:Connect(function() showOv(ov, true) end)            -- survol
				b.MouseLeave:Connect(function() showOv(ov, false) end)
			end
			tiles[i] = b
		end
		-- aperçu = 2 rangées ; le reste derrière « Voir tout »
		local limit = perRow * 2
		if #items > limit then
			for i = limit + 1, #items do tiles[i].Visible = false end
			local more = Instance.new("TextButton")
			more.Size = UDim2.new(1, 0, 0, IS_MOBILE and 24 or 28)
			more.BackgroundColor3 = C.BG_LIGHT
			more.AutoButtonColor = true
			more.BorderSizePixel = 0
			more.Font = FONT
			more.Text = "Voir tout (" .. #items .. ")"
			more.TextColor3 = C.TEXT_WHITE
			more.TextSize = IS_MOBILE and 11 or 13
			more.LayoutOrder = 5
			more.ZIndex = 13
			more.Parent = card
			corner(more, 7)
			local open = false
			more.MouseButton1Click:Connect(function()
				open = not open
				for i = limit + 1, #items do tiles[i].Visible = open end
				more.Text = open and "Réduire" or ("Voir tout (" .. #items .. ")")
			end)
		end
		if n > #items then
			line(6, string.format("(les %d plus récentes sur %d)", #items, n), C.TEXT_DIM)
		end
	end
