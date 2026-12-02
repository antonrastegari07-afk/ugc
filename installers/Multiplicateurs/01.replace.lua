end)()

--════════════════════════════════════════════════════════════════════════════
-- ⚡ BLOC 18 — MULTIPLICATEURS   [MultiReg v2]
--   L'entrée « 👑 VIP » de l'accueil devient « ⚡ MULTIPLICATEURS ».
--   📊 Résumé  : total par pass (VIP · x2 · x5 · x10), combinaisons, d'où ils viennent
--   📋 Liste   : filtre par pass (un ou plusieurs), « exactement », source, nom / ID
--   🕒 Récents : derniers achats / cadeaux / retraits
--   👑 VIP     : ta gestion VIP habituelle (inchangée)
--   Chiffres PRÉCALCULÉS par le serveur (MultiplierRegistry) : ouverture instantanée.
--   IIFE : aucune variable locale ajoutée au script principal.
--   v2 : lignes LÉGÈRES (image Roblox directe) → ZÉRO requête DataStore par ligne.
--        (v1 utilisait les lignes du panel qui lisent points / Robux / ban / dernière
--         connexion de CHAQUE joueur affiché → trop de requêtes d'un coup.)
--        Récents affichés par 25.
--════════════════════════════════════════════════════════════════════════════
;(function()
	local GOLD = Color3.fromRGB(255, 205, 60)
	local PASS = {
		{ key = "vip", bit = 1, label = "👑 VIP", short = "VIP", color = Color3.fromRGB(255, 205, 60) },
		{ key = "x2",  bit = 2, label = "⚡ x2",  short = "x2",  color = Color3.fromRGB(120, 205, 255) },
		{ key = "x5",  bit = 4, label = "⚡ x5",  short = "x5",  color = Color3.fromRGB(190, 130, 255) },
		{ key = "x10", bit = 8, label = "⚡ x10", short = "x10", color = Color3.fromRGB(255, 120, 120) },
	}
	local SRC = { buy = "🛒 Achat", site = "🌐 Hors jeu", gift = "🎁 Cadeau", admin = "🛠️ Admin",
		sub = "🔁 Abonnement", before = "📦 Avant", gone = "❌ Retiré", ["?"] = "❔" }
	local SRC_ORDER = { "buy", "site", "gift", "admin", "sub", "before" }
	local S = { tab = "sum", data = nil, loading = false, err = nil,
		mask = 0, exact = false, src = nil, q = "", rows = nil, matched = 0, offset = 0, listLoading = false, listErr = nil,
		recentShown = 25 }
	local screen

	local function call(action, arg)
		local f = ReplicatedStorage:FindFirstChild("AdminMultiplierRegistry")
		if not f then return nil, "Le script serveur MultiplierRegistry est absent (relance l'installeur)." end
		local ok, res = pcall(function() return f:InvokeServer(action, arg) end)
		if not ok then return nil, tostring(res) end
		if type(res) ~= "table" or not res.ok then return nil, (type(res) == "table" and res.msg) or "réponse invalide" end
		return res
	end
	local function ago(t)
		t = tonumber(t)
		if not t or t <= 0 then return "?" end
		local a = os.time() - t
		if a < 60 then return a .. " s" end
		if a < 3600 then return math.floor(a / 60) .. " min" end
		if a < 86400 then return math.floor(a / 3600) .. " h" end
		return math.floor(a / 86400) .. " j"
	end
	local function maskText(m)
		local t = {}
		for _, P in ipairs(PASS) do if bit32.band(m, P.bit) ~= 0 then table.insert(t, P.short) end end
		return #t > 0 and table.concat(t, " + ") or "—"
	end
	local function fmt(n)
		n = tonumber(n) or 0
		local s = tostring(math.floor(n))
		return (s:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", ""))
	end
	local function box(parent, order, h, col)
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, 0, 0, h)
		f.BackgroundColor3 = C.BG_DARK
		f.BorderSizePixel = 0
		f.LayoutOrder = order
		f.ZIndex = 11
		f.Parent = parent
		corner(f, 10) ; stroke(f, col or C.BORDER_SUBTLE, 1)
		return f
	end
	local function note(parent, order, text, col)
		local f = box(parent, order, IS_MOBILE and 56 or 64, col)
		label(f, { text = text, size = UDim2.new(1, -16, 1, 0), position = UDim2.new(0, 8, 0, 0),
			color = col or C.TEXT_GREY, textSize = IS_MOBILE and 11 or 13, wrapped = true, zIndex = 12 })
	end
	local function chip(parent, text, on, col, onClick)
		local b = Instance.new("TextButton")
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.BackgroundColor3 = on and col or C.BG_DARK
		b.Font = FONT
		b.Text = text
		b.TextColor3 = on and Color3.new(0, 0, 0) or C.TEXT_WHITE
		b.TextSize = IS_MOBILE and 10 or 12
		b.ZIndex = 12
		b.Parent = parent
		corner(b, 7) ; stroke(b, on and col or C.BORDER_SUBTLE, 1)
		b.MouseButton1Click:Connect(onClick)
		return b
	end
	local function chipRow(parent, order, n)
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, 0, 0, 0)
		f.AutomaticSize = Enum.AutomaticSize.Y
		f.BackgroundTransparency = 1
		f.LayoutOrder = order
		f.ZIndex = 11
		f.Parent = parent
		local g = Instance.new("UIGridLayout")
		local inner = panelSize().X.Offset - PAD * 2
		local gap = 4
		g.CellSize = UDim2.new(0, math.floor((inner - gap * (n - 1)) / n), 0, IS_MOBILE and 24 or 28)
		g.CellPadding = UDim2.new(0, gap, 0, gap)
		g.SortOrder = Enum.SortOrder.LayoutOrder
		g.Parent = f
		return f
	end
	local function openPlayer(uid)
		if uid then openProfileDetail(tostring(uid), function() screen(false) end) end
	end
	-- 🪶 Ligne LÉGÈRE : miniature servie directement par Roblox (rbxthumb), aucun appel
	--    serveur, aucune lecture DataStore. Le détail complet s'ouvre au tap.
	local function lightRow(parent, order, uid, title, sub, tag, tagColor, accent, onClick)
		local h = IS_MOBILE and 44 or 52
		local row = Instance.new("TextButton")
		row.Size = UDim2.new(1, 0, 0, h)
		row.BackgroundColor3 = C.BG_DARK
		row.AutoButtonColor = false
		row.BorderSizePixel = 0
		row.Text = ""
		row.LayoutOrder = order
		row.ZIndex = 11
		row.Parent = parent
		corner(row, 9)
		local rs = stroke(row, C.BORDER_SUBTLE, 1)
		local av = Instance.new("ImageLabel")
		local a = h - 10
		av.Size = UDim2.new(0, a, 0, a)
		av.Position = UDim2.new(0, 6, 0.5, 0)
		av.AnchorPoint = Vector2.new(0, 0.5)
		av.BackgroundColor3 = C.BG_ITEM
		av.BorderSizePixel = 0
		av.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(tonumber(uid) or 1) .. "&w=60&h=60"
		av.ZIndex = 12
		av.Parent = row
		corner(av, a)
		local x = 6 + a + 8
		local tagW = IS_MOBILE and 92 or 130
		label(row, { text = title, size = UDim2.new(1, -x - tagW - 10, 0, IS_MOBILE and 18 or 22),
			position = UDim2.new(0, x, 0, IS_MOBILE and 4 or 5), xAlign = Enum.TextXAlignment.Left,
			color = C.TEXT_WHITE, textSize = IS_MOBILE and 12 or 15, truncate = true, zIndex = 12 })
		label(row, { text = sub, size = UDim2.new(1, -x - tagW - 10, 0, 14),
			position = UDim2.new(0, x, 0, IS_MOBILE and 24 or 29), xAlign = Enum.TextXAlignment.Left,
			color = C.TEXT_GREY, textSize = IS_MOBILE and 9 or 11, truncate = true, zIndex = 12 })
		local tg = Instance.new("TextLabel")
		tg.AnchorPoint = Vector2.new(1, 0.5)
		tg.Position = UDim2.new(1, -8, 0.5, 0)
		tg.Size = UDim2.new(0, tagW, 0, IS_MOBILE and 20 or 24)
		tg.BackgroundColor3 = tagColor or C.BG_LIGHT
		tg.BorderSizePixel = 0
		tg.Font = FONT
		tg.Text = tag or ""
		tg.TextColor3 = C.TEXT_WHITE
		tg.TextSize = IS_MOBILE and 9 or 11
		tg.TextTruncate = Enum.TextTruncate.AtEnd
		tg.ZIndex = 12
		tg.Parent = row
		corner(tg, 6)
		row.MouseEnter:Connect(function() row.BackgroundColor3 = C.BG_MEDIUM ; rs.Color = accent or GOLD end)
		row.MouseLeave:Connect(function() row.BackgroundColor3 = C.BG_DARK ; rs.Color = C.BORDER_SUBTLE end)
		row.MouseButton1Click:Connect(onClick)
		return row
	end

	local function loadSummary(force)
		if S.loading then return end
		S.loading = true
		task.spawn(function()
			local res, err = call(force and "recount" or "summary")
			if res and force then
				local r2 = call("summary")
				if r2 then r2.snap = res.snap ; res = r2 end
			end
			S.loading = false
			if res then S.data, S.err = res, nil else S.err = err end
			if force then toast(res and "✅ Recompté" or ("⚠️ " .. tostring(err)), res ~= nil) end
			if currentScreen == "multi" and window.Visible then screen(false) end
		end)
	end
	local function loadList(more)
		if S.listLoading then return end
		S.listLoading = true
		local offset = more and (S.offset + #(S.rows or {})) or 0
		task.spawn(function()
			local res, err = call("list", { mask = S.mask, exact = S.exact, src = S.src, q = S.q, offset = offset })
			S.listLoading = false
			if res then
				if more and S.rows then
					for _, r in ipairs(res.rows) do table.insert(S.rows, r) end
				else
					S.rows, S.offset = res.rows, 0
				end
				S.matched, S.listErr = res.matched, nil
			else
				S.listErr = err
			end
			if currentScreen == "multi" and window.Visible and S.tab == "list" then screen(false) end
		end)
	end

	------------------------------------------------------------------ 📊 RÉSUMÉ
	local function renderSummary(body)
		local d = S.data
		local snap = d and d.snap
		if type(snap) ~= "table" then
			note(body, 2, "Aucun total encore calculé. Le serveur les calcule automatiquement "
				.. "(premier calcul ~2 min après le démarrage d'un serveur), ou appuie sur « 🔄 Recompter ».", C.TEXT_GREY)
		else
			local grid = Instance.new("Frame")
			grid.Size = UDim2.new(1, 0, 0, 0)
			grid.AutomaticSize = Enum.AutomaticSize.Y
			grid.BackgroundTransparency = 1
			grid.LayoutOrder = 2
			grid.ZIndex = 11
			grid.Parent = body
			local g = Instance.new("UIGridLayout")
			local inner = panelSize().X.Offset - PAD * 2
			local per = IS_MOBILE and 2 or 4
			g.CellSize = UDim2.new(0, math.floor((inner - 6 * (per - 1)) / per), 0, IS_MOBILE and 78 or 92)
			g.CellPadding = UDim2.new(0, 6, 0, 6)
			g.SortOrder = Enum.SortOrder.LayoutOrder
			g.Parent = grid
			for i, P in ipairs(PASS) do
				local t = Instance.new("TextButton")
				t.AutoButtonColor = false
				t.BackgroundColor3 = C.BG_DARK
				t.BorderSizePixel = 0
				t.Text = ""
				t.LayoutOrder = i
				t.ZIndex = 12
				t.Parent = grid
				corner(t, 10) ; stroke(t, P.color, 2)
				label(t, { text = P.label, size = UDim2.new(1, 0, 0, 18), position = UDim2.new(0, 0, 0, 6),
					color = P.color, textSize = IS_MOBILE and 12 or 14, zIndex = 13 })
				label(t, { text = fmt(snap.p and snap.p[P.key] or 0), size = UDim2.new(1, 0, 0, 30),
					position = UDim2.new(0, 0, 0, IS_MOBILE and 22 or 26), color = C.TEXT_WHITE,
					textSize = IS_MOBILE and 22 or 28, zIndex = 13 })
				local parts = {}
				local s = snap.s and snap.s[P.key] or {}
				for _, k in ipairs(SRC_ORDER) do
					if (tonumber(s[k]) or 0) > 0 then table.insert(parts, string.split(SRC[k], " ")[1] .. " " .. fmt(s[k])) end
				end
				label(t, { text = table.concat(parts, "  "), size = UDim2.new(1, -8, 0, 14),
					position = UDim2.new(0, 4, 1, IS_MOBILE and -18 or -22), color = C.TEXT_GREY,
					textSize = IS_MOBILE and 9 or 11, truncate = true, zIndex = 13 })
				t.MouseButton1Click:Connect(function()
					S.tab, S.mask, S.exact, S.src, S.q, S.rows = "list", P.bit, false, nil, "", nil
					screen(false)
				end)
			end
			sectionLabel(body, 3, string.format("👥 %s joueurs ont au moins un multiplicateur  ·  calculé il y a %s",
				fmt(snap.total), ago(snap.at)))
			-- combinaisons (2 pass ou plus)
			local combos = {}
			for k, n in pairs(snap.c or {}) do
				local m = tonumber(k) or 0
				local bits = 0
				for _, P in ipairs(PASS) do if bit32.band(m, P.bit) ~= 0 then bits += 1 end end
				if bits >= 2 and (tonumber(n) or 0) > 0 then table.insert(combos, { m = m, n = tonumber(n) }) end
			end
			table.sort(combos, function(a, b) return a.n > b.n end)
			sectionLabel(body, 4, "🔀 PLUSIEURS PASS (tap = la liste exacte)")
			if #combos == 0 then
				note(body, 5, "Personne n'a encore plusieurs pass.", C.TEXT_DIM)
			end
			for i, cb in ipairs(combos) do
				local r = Instance.new("TextButton")
				r.Size = UDim2.new(1, 0, 0, IS_MOBILE and 30 or 36)
				r.BackgroundColor3 = C.BG_DARK
				r.AutoButtonColor = false
				r.BorderSizePixel = 0
				r.Text = ""
				r.LayoutOrder = 5 + i
				r.ZIndex = 11
				r.Parent = body
				corner(r, 8) ; stroke(r, C.BORDER_SUBTLE, 1)
				label(r, { text = maskText(cb.m), size = UDim2.new(0.7, -10, 1, 0), position = UDim2.new(0, 10, 0, 0),
					xAlign = Enum.TextXAlignment.Left, color = C.TEXT_WHITE, textSize = IS_MOBILE and 12 or 14, zIndex = 12 })
				label(r, { text = fmt(cb.n) .. " joueurs", size = UDim2.new(0.3, -10, 1, 0), position = UDim2.new(0.7, 0, 0, 0),
					xAlign = Enum.TextXAlignment.Right, color = GOLD, textSize = IS_MOBILE and 12 or 14, zIndex = 12 })
				r.MouseButton1Click:Connect(function()
					S.tab, S.mask, S.exact, S.src, S.q, S.rows = "list", cb.m, true, nil, "", nil
					screen(false)
				end)
			end
		end
		-- état du rattrapage
		local bf = d and d.bf
		local bfText
		if type(bf) == "table" and bf.done then
			bfText = "✅ Anciens joueurs : rattrapage terminé (" .. fmt(bf.n) .. " vérifiés)"
		elseif type(bf) == "table" then
			bfText = "⏳ Anciens joueurs : rattrapage en cours, " .. fmt(bf.n) .. " vérifiés (en arrière-plan, sans lag)"
		else
			bfText = "⏳ Rattrapage des anciens joueurs : démarre tout seul ~2 min après le lancement d'un serveur"
		end
		sectionLabel(body, 900, bfText)
		local wrap = Instance.new("Frame")
		wrap.Size = UDim2.new(1, 0, 0, IS_MOBILE and 36 or 44)
		wrap.BackgroundTransparency = 1
		wrap.LayoutOrder = 901
		wrap.ZIndex = 11
		wrap.Parent = body
		local b = actionButton(wrap, { color = C.TURQUOISE_DARK, strokeColor = C.TURQUOISE,
			text = S.loading and "⏳ ..." or "🔄 Recompter maintenant", textSize = IS_MOBILE and 12 or 15, zIndex = 12 })
		b.MouseButton1Click:Connect(function() loadSummary(true) ; screen(false) end)
		if d and d.studio then
			sectionLabel(body, 902, "🧪 Studio : lecture seule (rien n'est enregistré ici)")
		end
	end

	------------------------------------------------------------------ 📋 LISTE
	local function renderList(body)
		sectionLabel(body, 2, "PASS POSSÉDÉS (tous ceux cochés)")
		local r1 = chipRow(body, 3, 5)
		for i, P in ipairs(PASS) do
			local on = bit32.band(S.mask, P.bit) ~= 0
			chip(r1, P.label, on, P.color, function()
				S.mask = on and bit32.band(S.mask, bit32.bnot(P.bit)) or bit32.bor(S.mask, P.bit)
				S.rows = nil ; screen(false)
			end).LayoutOrder = i
		end
		chip(r1, S.exact and "🎯 Exact" or "➕ Au moins", S.exact, GOLD, function()
			S.exact = not S.exact ; S.rows = nil ; screen(false)
		end).LayoutOrder = 9
		sectionLabel(body, 4, "SOURCE")
		local r2 = chipRow(body, 5, 4)
		chip(r2, "Toutes", S.src == nil, C.TURQUOISE, function() S.src = nil ; S.rows = nil ; screen(false) end).LayoutOrder = 0
		for i, k in ipairs(SRC_ORDER) do
			chip(r2, SRC[k], S.src == k, C.TURQUOISE, function()
				S.src = (S.src == k) and nil or k ; S.rows = nil ; screen(false)
			end).LayoutOrder = i
		end
		-- recherche
		local sw = Instance.new("Frame")
		sw.Size = UDim2.new(1, 0, 0, IS_MOBILE and 32 or 40)
		sw.BackgroundTransparency = 1
		sw.LayoutOrder = 6
		sw.ZIndex = 11
		sw.Parent = body
		local tb = Instance.new("TextBox")
		tb.Size = UDim2.new(1, 0, 1, 0)
		tb.BackgroundColor3 = C.BG_DARK
		tb.BorderSizePixel = 0
		tb.Font = FONT
		tb.PlaceholderText = "🔎 Nom ou ID (Entrée)…"
		tb.PlaceholderColor3 = C.TEXT_DIM
		tb.Text = S.q
		tb.TextColor3 = C.TEXT_WHITE
		tb.TextSize = IS_MOBILE and 12 or 14
		tb.TextXAlignment = Enum.TextXAlignment.Left
		tb.ClearTextOnFocus = false
		tb.ZIndex = 12
		tb.Parent = sw
		corner(tb, 8) ; stroke(tb, C.BORDER_SUBTLE, 1)
		local tp = Instance.new("UIPadding") ; tp.PaddingLeft = UDim.new(0, 10) ; tp.Parent = tb
		tb.FocusLost:Connect(function(enter)
			if enter then S.q = tb.Text:gsub("^%s+", ""):gsub("%s+$", "") ; S.rows = nil ; screen(false) end
		end)

		if not S.rows then
			if not S.listLoading and not S.listErr then loadList(false) end
			note(body, 7, S.listErr and ("⚠️ " .. S.listErr) or "Chargement…", S.listErr and C.ORANGE or C.TEXT_GREY)
			if S.listErr then S.listErr = nil end
			return
		end
		sectionLabel(body, 7, string.format("%s joueur(s)%s", fmt(S.matched),
			S.mask == 0 and " avec au moins un multiplicateur" or (" · " .. (S.exact and "exactement " or "") .. maskText(S.mask))))
		for i, r in ipairs(S.rows) do
			local src = ""
			if type(r.s) == "table" then
				for _, P in ipairs(PASS) do
					if bit32.band(r.m or 0, P.bit) ~= 0 and r.s[P.key] then
						src = string.split(SRC[r.s[P.key]] or "?", " ")[1]
						if bit32.band(S.mask, P.bit) ~= 0 then break end
					end
				end
			end
			lightRow(body, 10 + i, r.u, tostring(r.d or r.n or r.u),
				"@" .. tostring(r.n or r.u) .. "  ·  depuis " .. ago(r.t),
				src .. " " .. maskText(r.m or 0):gsub(" %+ ", "+"), C.BG_LIGHT, GOLD,
				function() openPlayer(r.u) end)
		end
		if S.matched > #S.rows then
			local wrap = Instance.new("Frame")
			wrap.Size = UDim2.new(1, 0, 0, IS_MOBILE and 34 or 42)
			wrap.BackgroundTransparency = 1
			wrap.LayoutOrder = 100000
			wrap.ZIndex = 11
			wrap.Parent = body
			local b = actionButton(wrap, { color = C.BG_LIGHT, strokeColor = C.BORDER_BRIGHT,
				text = S.listLoading and "⏳ ..." or ("⬇️ Charger plus (" .. fmt(S.matched - #S.rows) .. " restants)"),
				textSize = IS_MOBILE and 12 or 14, zIndex = 12 })
			b.MouseButton1Click:Connect(function() loadList(true) end)
		end
	end

	------------------------------------------------------------------ 🕒 RÉCENTS
	local function renderRecent(body)
		local list = S.data and S.data.recent or {}
		if #list == 0 then
			note(body, 2, "Rien pour l'instant. Les achats en jeu, achats hors jeu détectés, cadeaux, "
				.. "octrois admin et retraits apparaîtront ici.", C.TEXT_DIM)
			return
		end
		local shown = math.min(#list, S.recentShown)
		for i = 1, shown do
			local ev = list[i]
			local P
			for _, x in ipairs(PASS) do if x.key == ev.k then P = x end end
			lightRow(body, 1 + i, ev.u, tostring(ev.d or ev.n or ev.u),
				"@" .. tostring(ev.n or ev.u) .. "  ·  il y a " .. ago(ev.t),
				(P and P.short or "?") .. " · " .. (SRC[ev.s] or "?"),
				ev.s == "gone" and C.RED_DARK or C.BG_LIGHT, P and P.color or GOLD,
				function() openPlayer(ev.u) end)
		end
		if #list > shown then
			local wrap = Instance.new("Frame")
			wrap.Size = UDim2.new(1, 0, 0, IS_MOBILE and 34 or 42)
			wrap.BackgroundTransparency = 1
			wrap.LayoutOrder = 100000
			wrap.ZIndex = 11
			wrap.Parent = body
			local b = actionButton(wrap, { color = C.BG_LIGHT, strokeColor = C.BORDER_BRIGHT,
				text = "⬇️ Voir plus (" .. (#list - shown) .. ")", textSize = IS_MOBILE and 12 or 14, zIndex = 12 })
			b.MouseButton1Click:Connect(function() S.recentShown += 25 ; screen(false) end)
		end
	end

	------------------------------------------------------------------ 🖥️ ÉCRAN
	local previousOpenAction = openAction
	screen = function(reset)
		currentScreen = "multi"
		if reset then S.tab = "sum" ; S.rows = nil ; S.recentShown = 25 end
		local body = buildScreen("⚡ MULTIPLICATEURS", true, GOLD, nil, function()
			S.rows = nil
			loadSummary(false)
			screen(false)
		end)
		acTabBar(body, 0, {
			{ id = "sum",    label = "📊 Résumé" },
			{ id = "list",   label = "📋 Liste" },
			{ id = "recent", label = "🕒 Récents" },
			{ id = "vip",    label = "👑 Gérer VIP" },
		}, S.tab, GOLD, function(id)
			if id == "vip" then
				previousOpenAction({ id = "vip", name = "👑 VIP", color = GOLD })
				return
			end
			S.tab = id
			screen(false)
		end)
		if not S.data and not S.loading then
			if S.err then
				note(body, 1, "⚠️ " .. tostring(S.err) .. "\nAppuie sur 🔄 pour réessayer.", C.ORANGE)
				S.err = nil
				return
			end
			loadSummary(false)
		end
		if S.tab == "list" then
			renderList(body)
		elseif not S.data then
			note(body, 1, "Chargement…", C.TEXT_GREY)
		elseif S.tab == "recent" then
			renderRecent(body)
		else
			renderSummary(body)
		end
	end

	-- 🔗 L'entrée VIP de l'accueil ouvre maintenant ce hub (même place, nouveau nom)
	for _, a in ipairs(ACTIONS) do
		if a.id == "vip" then a.name = "⚡ MULTIPLICATEURS" end
	end
	openAction = function(a)
		if a and a.id == "vip" then screen(true) return end
		return previousOpenAction(a)
	end
	print("✅ Bloc 18 chargé — ⚡ Multiplicateurs")
end)()

print("✅ ADMIN PANEL CLIENT chargé (Mobile: " .. tostring(IS_MOBILE) .. ")")
