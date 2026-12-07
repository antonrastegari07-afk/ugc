			b.LayoutOrder = 4; b.ZIndex = 12; b.Parent = box
		end

		S.pv = box  -- [Fixes128] pour rafraîchir l'aperçu seul
		return box
	end

	-- [Fixes128] ✏️ ÉDITEUR DE TEXTE EN BLOCS
	--  Chaque bloc = un type (titre, texte, liste…), une couleur et une taille.
	--  Tout est encodé dans d.body (voir WNB plus haut) : le serveur n'y voit
	--  qu'un texte, comme avant.
	local function blockEditor(parent, order, d, saveText)
		if S.blkFor ~= d then
			S.blk = WNB.parse(d.body) or {}
			S.blkFor = d
		end
		local blocks = S.blk
		local MOB = IS_MOBILE
		local H  = MOB and 26 or 30
		local TS = MOB and 11 or 13

		local function sync()
			d.body = WNB.encode(blocks)
			S.dirty = true
			if S.saveLbl and S.saveLbl.Parent then S.saveLbl.Text = saveText end
		end

		-- Redessine l'écran SANS remonter tout en haut de la liste
		local function redraw(from)
			local sf = from and from:FindFirstAncestorOfClass("ScrollingFrame")
			local y = sf and sf.CanvasPosition.Y or 0
			screen(false)
			for _, ch in ipairs(window:GetChildren()) do
				if ch:IsA("ScrollingFrame") then
					local function put()
						if ch.Parent then ch.CanvasPosition = Vector2.new(0, y) end
					end
					put(); task.defer(put); task.delay(0.06, put)
					break
				end
			end
		end

		-- Met à jour seulement l'aperçu (après la frappe)
		local function refreshPreview()
			local pv = S.pv
			if pv and pv.Parent then
				local par, ord = pv.Parent, pv.LayoutOrder
				pv:Destroy()
				previewCard(par, ord)
			end
		end

		local function grid(par, ord, cell)
			local g = Instance.new("Frame")
			g.Size = UDim2.new(1, 0, 0, 0)
			g.AutomaticSize = Enum.AutomaticSize.Y
			g.BackgroundTransparency = 1
			g.LayoutOrder = ord
			g.ZIndex = 12
			g.Parent = par
			local l = Instance.new("UIGridLayout")
			l.CellSize = cell
			l.CellPadding = UDim2.new(0, 5, 0, 5)
			l.SortOrder = Enum.SortOrder.LayoutOrder
			l.Parent = g
			return g
		end

		local function chip(par, ord, text, on, col, fn)
			local b = Instance.new("TextButton")
			b.BackgroundColor3 = on and (col or BELL) or C.BG_LIGHT
			b.AutoButtonColor = true
			b.BorderSizePixel = 0
			b.Font = FONT
			b.Text = text
			b.TextColor3 = on and C.BG_BLACK or C.TEXT_WHITE
			b.TextSize = TS
			b.TextTruncate = Enum.TextTruncate.AtEnd
			b.LayoutOrder = ord
			b.ZIndex = 13
			b.Parent = par
			corner(b, 6)
			b.MouseButton1Click:Connect(fn)
			return b
		end

		local function small(par, ord, text)
			local l = label(par, { text = text, size = UDim2.new(1, 0, 0, MOB and 13 or 15),
				xAlign = Enum.TextXAlignment.Left, color = C.TEXT_DIM,
				textSize = MOB and 10 or 12, zIndex = 12 })
			l.LayoutOrder = ord
			return l
		end

		local wrap = Instance.new("Frame")
		wrap.Size = UDim2.new(1, 0, 0, 0)
		wrap.AutomaticSize = Enum.AutomaticSize.Y
		wrap.BackgroundTransparency = 1
		wrap.LayoutOrder = order
		wrap.ZIndex = 11
		wrap.Parent = parent
		local wl = Instance.new("UIListLayout")
		wl.Padding = UDim.new(0, MOB and 7 or 9)
		wl.SortOrder = Enum.SortOrder.LayoutOrder
		wl.Parent = wrap

		if #blocks == 0 then
			note(wrap, 0, "Aucun bloc pour l'instant. Choisis plus bas ce que tu veux "
				.. "ajouter : un Titre, puis du Texte, par exemple 👇", C.TEXT_DIM)
		end

		for i, b in ipairs(blocks) do
			local T = WNB.TYPES[b.type] or WNB.TYPES.text

			local card = Instance.new("Frame")
			card.Size = UDim2.new(1, 0, 0, 0)
			card.AutomaticSize = Enum.AutomaticSize.Y
			card.BackgroundColor3 = C.BG_DARK
			card.BorderSizePixel = 0
			card.LayoutOrder = i
			card.ZIndex = 11
			card.Parent = wrap
			corner(card, 9); stroke(card, C.BORDER_SUBTLE, 1)
			padding(card, MOB and 7 or 9)
			local cl = Instance.new("UIListLayout")
			cl.Padding = UDim.new(0, MOB and 5 or 6)
			cl.SortOrder = Enum.SortOrder.LayoutOrder
			cl.Parent = card

			-- En-tête : numéro + type, puis ▲ ▼ ✕
			local head = Instance.new("Frame")
			head.Size = UDim2.new(1, 0, 0, H)
			head.BackgroundTransparency = 1
			head.LayoutOrder = 1
			head.ZIndex = 12
			head.Parent = card
			label(head, { text = "BLOC " .. i .. "  ·  " .. T.name,
				size = UDim2.new(1, -(H * 3 + 18), 1, 0), xAlign = Enum.TextXAlignment.Left,
				color = BELL, textSize = MOB and 12 or 14, truncate = true, zIndex = 13 })

			local function mini(slot, txt, col, fn)
				local m = Instance.new("TextButton")
				m.AnchorPoint = Vector2.new(1, 0)
				m.Position = UDim2.new(1, -(slot - 1) * (H + 5), 0, 0)
				m.Size = UDim2.new(0, H, 0, H)
				m.BackgroundColor3 = col
				m.AutoButtonColor = true
				m.BorderSizePixel = 0
				m.Font = FONT
				m.Text = txt
				m.TextColor3 = C.TEXT_WHITE
				m.TextSize = TS + 2
				m.ZIndex = 13
				m.Parent = head
				corner(m, 6)
				m.MouseButton1Click:Connect(function() fn(m) end)
				return m
			end
			-- Supprimer : 2 appuis (le 1er arme, le 2e confirme)
			local armed = false
			mini(1, "✕", C.RED, function(m)
				if not armed then
					armed = true
					m.Text = "OK?"
					m.TextSize = TS - 1
					return
				end
				table.remove(blocks, i)
				sync(); redraw(wrap)
			end)
			mini(2, "▼", C.BG_LIGHT, function()
				if i < #blocks then
					blocks[i], blocks[i + 1] = blocks[i + 1], blocks[i]
					sync(); redraw(wrap)
				end
			end)
			mini(3, "▲", C.BG_LIGHT, function()
				if i > 1 then
					blocks[i], blocks[i - 1] = blocks[i - 1], blocks[i]
					sync(); redraw(wrap)
				end
			end)

			-- Type
			local tg = grid(card, 2, UDim2.new(0.25, -4, 0, H))
			for j, key in ipairs(WNB.ORDER) do
				chip(tg, j, WNB.TYPES[key].name, b.type == key, BELL, function()
					if b.type ~= key then
						b.type = key
						sync(); redraw(wrap)
					end
				end)
			end

			-- Texte
			if not T.line then
				local tb = Instance.new("TextBox")
				tb.Size = UDim2.new(1, 0, 0, 0)
				tb.AutomaticSize = Enum.AutomaticSize.Y
				tb.BackgroundColor3 = C.BG_ITEM
				tb.BorderSizePixel = 0
				tb.FontFace = WNB.FACES.medium
				tb.ClearTextOnFocus = false
				tb.MultiLine = true
				tb.TextWrapped = true
				tb.TextXAlignment = Enum.TextXAlignment.Left
				tb.TextYAlignment = Enum.TextYAlignment.Top
				tb.Text = b.text or ""
				tb.PlaceholderText = T.bullet and "Un élément par ligne (Entrée = élément suivant)"
					or "Écris ici..."
				tb.PlaceholderColor3 = C.TEXT_DIM
				tb.TextColor3 = C.TEXT_WHITE
				tb.TextSize = MOB and 13 or 15
				tb.LayoutOrder = 3
				tb.ZIndex = 13
				tb.Parent = card
				corner(tb, 7); stroke(tb, BELL_D, 1)
				local sc = Instance.new("UISizeConstraint")
				sc.MinSize = Vector2.new(0, MOB and 36 or 42)
				sc.Parent = tb
				local tp = Instance.new("UIPadding")
				tp.PaddingTop = UDim.new(0, 7); tp.PaddingBottom = UDim.new(0, 7)
				tp.PaddingLeft = UDim.new(0, 9); tp.PaddingRight = UDim.new(0, 9)
				tp.Parent = tb

				tb:GetPropertyChangedSignal("Text"):Connect(function()
					b.text = tb.Text
					local over = #WNB.encode(blocks) - WNB.MAX
					if over > 0 then
						-- Trop long : on coupe (sans laisser un caractère accentué à moitié)
						local cut = tb.Text:sub(1, math.max(0, #tb.Text - over))
						cut = cut:gsub("[\192-\255][\128-\191]*$", "")
						b.text = cut
						tb.Text = cut
						return
					end
					sync()
				end)
				tb.FocusLost:Connect(refreshPreview)
			end

			-- Couleur (A = couleur normale du type)
			small(card, 4, "Couleur")
			local cg = grid(card, 5, UDim2.new(0, H, 0, H))
			local function swatch(j, hex)
				local on = (b.color or "") == hex
				local s = Instance.new("TextButton")
				s.BackgroundColor3 = WNB.color(hex, T.col)
				s.AutoButtonColor = true
				s.BorderSizePixel = 0
				s.Font = FONT
				s.Text = (hex == "") and "A" or ""
				s.TextColor3 = Color3.fromRGB(20, 20, 26)
				s.TextSize = TS
				s.LayoutOrder = j
				s.ZIndex = 13
				s.Parent = cg
				corner(s, 6)
				stroke(s, on and Color3.new(1, 1, 1) or C.BORDER_SUBTLE, on and 3 or 1)
				s.MouseButton1Click:Connect(function()
					if (b.color or "") ~= hex then
						b.color = hex
						sync(); redraw(wrap)
					end
				end)
			end
			swatch(0, "")
			for j, hex in ipairs(WNB.COLORS) do swatch(j, hex) end

			-- Taille
			if not T.line then
				small(card, 6, "Taille")
				local sg = grid(card, 7, UDim2.new(0.2, -4, 0, H))
				local cur = (b.size and b.size > 0) and b.size or 3
				for j, nm in ipairs(WNB.SIZES) do
					chip(sg, j, nm, cur == j, CYAN, function()
						local v = (j == 3) and 0 or j
						if (b.size or 0) ~= v then
							b.size = v
							sync(); redraw(wrap)
						end
					end)
				end
			end
		end

		-- Ajouter un bloc
		small(wrap, 1000, "➕ AJOUTER UN BLOC (il arrive tout en bas)")
		local ag = grid(wrap, 1001, UDim2.new(0.25, -4, 0, H + 4))
		for j, key in ipairs(WNB.ORDER) do
			chip(ag, j, "+ " .. WNB.TYPES[key].name, false, nil, function()
				if #blocks >= 30 then toast("30 blocs maximum", false) return end
				table.insert(blocks, { type = key, color = "", size = 0, text = "" })
				sync(); redraw(wrap)
			end)
		end
		small(wrap, 1002, #d.body .. " / " .. WNB.MAX .. " caractères utilisés")

		return wrap
	end

	local function renderPost(body)