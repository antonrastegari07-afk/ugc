--════════════════════════════════════════════════════════════════════════════
-- ⚡ BLOC 18 — MULTIPLICATEURS   [MultiReg v3]
--   L'entrée « 👑 VIP » de l'accueil devient « ⚡ MULTIPLICATEURS ».
--   📊 Résumé      : pass PERMANENTS (VIP · x2 · x5 · x10) + abonnements actifs
--   📋 Liste       : filtre par pass, « exactement », source, nom / ID
--   🔁 Abonnements : actifs (finissent bientôt d'abord) ou terminés, avec les dates
--   🕒 Récents     : achats, cadeaux, abonnements, retraits
--   👑 VIP         : ta gestion VIP habituelle (inchangée)
--   Toucher une ligne = ouvrir le profil du joueur (retour = revient ici).
--   v3 : • l'abonnement n'est plus mélangé avec les pass permanents (filtre « Abonnement » réparé)
--        • un abonnement terminé n'est plus affiché comme actif
--        • « ❌ Retiré » n'apparaît plus quand seul un abonnement s'arrête
--   IIFE : aucune variable locale ajoutée au script principal (limite des 200 variables).
--════════════════════════════════════════════════════════════════════════════
;(function()
	local GOLD = Color3.fromRGB(255, 205, 60)
	local SUBC = Color3.fromRGB(120, 230, 170)
	local PASS = {
		{ key = "vip", bit = 1, label = "👑 VIP", short = "VIP", color = Color3.fromRGB(255, 205, 60) },
		{ key = "x2",  bit = 2, label = "⚡ x2",  short = "x2",  color = Color3.fromRGB(120, 205, 255) },
		{ key = "x5",  bit = 4, label = "⚡ x5",  short = "x5",  color = Color3.fromRGB(190, 130, 255) },
		{ key = "x10", bit = 8, label = "⚡ x10", short = "x10", color = Color3.fromRGB(255, 120, 120) },
	}
	local SUBP = { PASS[3], PASS[4] }   -- seuls x5 et x10 existent en abonnement
	local SRC = { buy = "🛒 Achat", site = "🌐 Hors jeu", gift = "🎁 Cadeau", admin = "🛠️ Admin",
		sub = "🔁 Abonnement", subrenew = "🔁 Renouvelé", subold = "⌛ Abo fini", before = "📦 Avant",
		gone = "❌ Retiré", perm = "🔒 Permanent", ["?"] = "❔ Inconnue" }
	local SRC_ORDER = { "perm", "buy", "site", "gift", "admin", "before", "sub", "subold" }
	local S = { tab = "sum", data = nil, loading = false, err = nil, recentShown = 25,
		L = {
			list = { mask = 0, exact = false, src = nil, q = "", rows = nil, matched = 0, loading = false, err = nil },
			subs = { mask = 0, exact = false, src = "sub", q = "", rows = nil, matched = 0, loading = false, err = nil },
		} }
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
	local function left(t)
		t = tonumber(t)
		if not t then return "?" end
		local a = t - os.time()
		if a <= 0 then return "fini" end
		if a < 3600 then return math.max(1, math.floor(a / 60)) .. " min" end
		if a < 86400 then return math.floor(a / 3600) .. " h" end
		return math.floor(a / 86400) .. " j"
	end
	local function day(t)
		t = tonumber(t)
		return t and os.date("%d/%m/%Y", t) or "?"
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
	-- abonnements actifs / terminés d'une ligne (x = { x5 = date de fin, x10 = … })
	local function subInfo(x)
		local act, old = {}, {}
		if type(x) == "table" then
			for _, P in ipairs(SUBP) do
				local t = tonumber(x[P.key])
				if t and t > os.time() then table.insert(act, { P = P, t = t })
				elseif t then table.insert(old, { P = P, t = t }) end
			end
		end
		return act, old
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
		b.TextTruncate = Enum.TextTruncate.AtEnd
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
		uid = tonumber(uid)
		if not uid then return end
		openProfileDetail(tostring(uid), function() screen(false) end)
	end
	-- 🪶 Ligne LÉGÈRE : miniature servie directement par Roblox (rbxthumb), aucun appel
	--    serveur, aucune lecture DataStore. Toucher la ligne = profil complet.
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
		local tagW = IS_MOBILE and 100 or 140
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
		row.Activated:Connect(onClick)   -- Activated : un vrai tap / clic (aussi sur mobile)
		return row
	end
	economy.MR_lightRow = lightRow   -- réutilisé par le bloc ⭐ Favoris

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
	local function loadList(kind, more)
		local L = S.L[kind]
		if L.loading then return end
		L.loading = true
		local offset = more and #(L.rows or {}) or 0
		task.spawn(function()
			local res, err = call("list", { mask = L.mask, exact = L.exact, src = L.src, q = L.q, offset = offset })
			L.loading = false
			if res then
				if more and L.rows then
					for _, r in ipairs(res.rows) do table.insert(L.rows, r) end
				else
					L.rows = res.rows
				end
				L.matched, L.err = res.matched, nil
			else
				L.err = err
			end
			if currentScreen == "multi" and window.Visible and (S.tab == kind) then screen(false) end
		end)
	end
	local function searchBox(body, order, L)
		local sw = Instance.new("Frame")
		sw.Size = UDim2.new(1, 0, 0, IS_MOBILE and 32 or 40)
		sw.BackgroundTransparency = 1
		sw.LayoutOrder = order
		sw.ZIndex = 11
		sw.Parent = body
		local tb = Instance.new("TextBox")
		tb.Size = UDim2.new(1, 0, 1, 0)
		tb.BackgroundColor3 = C.BG_DARK
		tb.BorderSizePixel = 0
		tb.Font = FONT
		tb.PlaceholderText = "🔎 Nom ou ID (Entrée)…"
		tb.PlaceholderColor3 = C.TEXT_DIM
		tb.Text = L.q
		tb.TextColor3 = C.TEXT_WHITE
		tb.TextSize = IS_MOBILE and 12 or 14
		tb.TextXAlignment = Enum.TextXAlignment.Left
		tb.ClearTextOnFocus = false
		tb.ZIndex = 12
		tb.Parent = sw
		corner(tb, 8) ; stroke(tb, C.BORDER_SUBTLE, 1)
		local tp = Instance.new("UIPadding") ; tp.PaddingLeft = UDim.new(0, 10) ; tp.Parent = tb
		tb.FocusLost:Connect(function(enter)
			if enter then L.q = tb.Text:gsub("^%s+", ""):gsub("%s+$", "") ; L.rows = nil ; screen(false) end
		end)
	end
	local function moreButton(body, text, fn)
		local wrap = Instance.new("Frame")
		wrap.Size = UDim2.new(1, 0, 0, IS_MOBILE and 34 or 42)
		wrap.BackgroundTransparency = 1
		wrap.LayoutOrder = 100000
		wrap.ZIndex = 11
		wrap.Parent = body
		local b = actionButton(wrap, { color = C.BG_LIGHT, strokeColor = C.BORDER_BRIGHT, text = text,
			textSize = IS_MOBILE and 12 or 14, zIndex = 12 })
		b.MouseButton1Click:Connect(fn)
	end
	-- texte « abonnement » d'une ligne
	local function subText(x)
		local act, old = subInfo(x)
		if #act > 0 then
			local t = {}
			for _, s in ipairs(act) do table.insert(t, "🔁 " .. s.P.short .. " → " .. left(s.t)) end
			return table.concat(t, " · "), true
		elseif #old > 0 then
			table.sort(old, function(a, b) return a.t > b.t end)
			return "⌛ " .. old[1].P.short .. " fini il y a " .. ago(old[1].t), false
		end
		return nil, false
	end

	------------------------------------------------------------------ 📊 RÉSUMÉ
	local function tile(grid, order, title, value, foot, col, onClick)
		local t = Instance.new("TextButton")
		t.AutoButtonColor = false
		t.BackgroundColor3 = C.BG_DARK
		t.BorderSizePixel = 0
		t.Text = ""
		t.LayoutOrder = order
		t.ZIndex = 12
		t.Parent = grid
		corner(t, 10) ; stroke(t, col, 2)
		label(t, { text = title, size = UDim2.new(1, 0, 0, 18), position = UDim2.new(0, 0, 0, 6),
			color = col, textSize = IS_MOBILE and 11 or 13, truncate = true, zIndex = 13 })
		label(t, { text = value, size = UDim2.new(1, 0, 0, 30),
			position = UDim2.new(0, 0, 0, IS_MOBILE and 22 or 26), color = C.TEXT_WHITE,
			textSize = IS_MOBILE and 22 or 28, zIndex = 13 })
		label(t, { text = foot or "", size = UDim2.new(1, -8, 0, 14),
			position = UDim2.new(0, 4, 1, IS_MOBILE and -18 or -22), color = C.TEXT_GREY,
			textSize = IS_MOBILE and 9 or 11, truncate = true, zIndex = 13 })
		t.Activated:Connect(onClick)
	end
	local function tileGrid(body, order, per)
		local grid = Instance.new("Frame")
		grid.Size = UDim2.new(1, 0, 0, 0)
		grid.AutomaticSize = Enum.AutomaticSize.Y
		grid.BackgroundTransparency = 1
		grid.LayoutOrder = order
		grid.ZIndex = 11
		grid.Parent = body
		local g = Instance.new("UIGridLayout")
		local inner = panelSize().X.Offset - PAD * 2
		g.CellSize = UDim2.new(0, math.floor((inner - 6 * (per - 1)) / per), 0, IS_MOBILE and 78 or 92)
		g.CellPadding = UDim2.new(0, 6, 0, 6)
		g.SortOrder = Enum.SortOrder.LayoutOrder
		g.Parent = grid
		return grid
	end
	local function goList(kind, mask, exact, src)
		local L = S.L[kind]
		S.tab = kind
		L.mask, L.exact, L.src, L.q, L.rows = mask, exact, src, "", nil
		screen(false)
	end
	local function renderSummary(body)
		local d = S.data
		local snap = d and d.snap
		if type(snap) ~= "table" then
			note(body, 2, "Aucun total encore calculé. Le serveur les calcule automatiquement "
				.. "(premier calcul ~2 min après le démarrage d'un serveur), ou appuie sur « 🔄 Recompter ».", C.TEXT_GREY)
		else
			sectionLabel(body, 2, "🔒 PASS PERMANENTS (tap = la liste)")
			local grid = tileGrid(body, 3, IS_MOBILE and 2 or 4)
			for i, P in ipairs(PASS) do
				local parts = {}
				local s = snap.s and snap.s[P.key] or {}
				for _, k in ipairs({ "buy", "site", "gift", "admin", "before", "?" }) do
					if (tonumber(s[k]) or 0) > 0 then table.insert(parts, string.split(SRC[k], " ")[1] .. " " .. fmt(s[k])) end
				end
				tile(grid, i, P.label, fmt(snap.p and snap.p[P.key] or 0), table.concat(parts, "  "), P.color, function()
					goList("list", P.bit, false, "perm")
				end)
			end
			sectionLabel(body, 4, "🔁 ABONNEMENTS 30 JOURS (tap = la liste)")
			local g2 = tileGrid(body, 5, IS_MOBILE and 2 or 4)
			local sub, old = type(snap.sub) == "table" and snap.sub or nil, type(snap.subOld) == "table" and snap.subOld or {}
			for i, P in ipairs(SUBP) do
				tile(g2, i, "🔁 " .. P.short .. " actifs", sub and fmt(sub[P.key] or 0) or "…",
					"⌛ " .. fmt(old[P.key] or 0) .. " terminés", SUBC, function()
						goList("subs", P.bit, false, "sub")
					end)
			end
			if not sub then
				note(body, 6, "Les abonnements apparaîtront au prochain recomptage (🔄 en bas).", C.TEXT_DIM)
			end
			sectionLabel(body, 7, string.format("👥 %s joueurs ont un pass permanent · %s un abonnement actif · calculé il y a %s",
				fmt(snap.total), fmt(snap.subTotal or 0), ago(snap.at)))
			-- combinaisons (2 pass ou plus)
			local combos = {}
			for k, n in pairs(snap.c or {}) do
				local m = tonumber(k) or 0
				local bits = 0
				for _, P in ipairs(PASS) do if bit32.band(m, P.bit) ~= 0 then bits += 1 end end
				if bits >= 2 and (tonumber(n) or 0) > 0 then table.insert(combos, { m = m, n = tonumber(n) }) end
			end
			table.sort(combos, function(a, b) return a.n > b.n end)
			sectionLabel(body, 8, "🔀 PLUSIEURS PASS PERMANENTS (tap = la liste exacte)")
			if #combos == 0 then
				note(body, 9, "Personne n'a encore plusieurs pass.", C.TEXT_DIM)
			end
			for i, cb in ipairs(combos) do
				local r = Instance.new("TextButton")
				r.Size = UDim2.new(1, 0, 0, IS_MOBILE and 30 or 36)
				r.BackgroundColor3 = C.BG_DARK
				r.AutoButtonColor = false
				r.BorderSizePixel = 0
				r.Text = ""
				r.LayoutOrder = 9 + i
				r.ZIndex = 11
				r.Parent = body
				corner(r, 8) ; stroke(r, C.BORDER_SUBTLE, 1)
				label(r, { text = maskText(cb.m), size = UDim2.new(0.7, -10, 1, 0), position = UDim2.new(0, 10, 0, 0),
					xAlign = Enum.TextXAlignment.Left, color = C.TEXT_WHITE, textSize = IS_MOBILE and 12 or 14, zIndex = 12 })
				label(r, { text = fmt(cb.n) .. " joueurs", size = UDim2.new(0.3, -10, 1, 0), position = UDim2.new(0.7, 0, 0, 0),
					xAlign = Enum.TextXAlignment.Right, color = GOLD, textSize = IS_MOBILE and 12 or 14, zIndex = 12 })
				r.Activated:Connect(function() goList("list", cb.m, true, "perm") end)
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

	------------------------------------------------------------------ 📋 LISTE (pass permanents + abonnements)
	local function renderRows(body, kind, startOrder)
		local L = S.L[kind]
		if not L.rows then
			if not L.loading and not L.err then loadList(kind, false) end
			note(body, startOrder, L.err and ("⚠️ " .. L.err) or "Chargement…", L.err and C.ORANGE or C.TEXT_GREY)
			if L.err then L.err = nil end
			return
		end
		local what
		if L.src == "sub" then what = "abonnement actif"
		elseif L.src == "subold" then what = "abonnement terminé"
		elseif L.src == "perm" then what = "pass permanent"
		elseif L.src then what = "source " .. (SRC[L.src] or L.src)
		else what = "pass permanent ou abonnement actif" end
		sectionLabel(body, startOrder, string.format("%s joueur(s) · %s%s", fmt(L.matched), what,
			L.mask == 0 and "" or (" · " .. (L.exact and "exactement " or "") .. maskText(L.mask))))
		if #L.rows == 0 then
			note(body, startOrder + 1, "Personne pour ce filtre.", C.TEXT_DIM)
		end
		for i, r in ipairs(L.rows) do
			local st, active = subText(r.x)
			local tag, tagCol
			if kind == "subs" then
				local act, old = subInfo(r.x)
				if L.src == "sub" and #act > 0 then
					table.sort(act, function(a, b) return a.t < b.t end)
					tag = "🔁 " .. act[1].P.short .. " · " .. left(act[1].t)
					tagCol = (act[1].t - os.time() < 3 * 86400) and C.ORANGE_DARK or C.GREEN_DARK
				elseif #old > 0 then
					table.sort(old, function(a, b) return a.t > b.t end)
					tag = "⌛ " .. old[1].P.short .. " · " .. day(old[1].t)
					tagCol = C.BG_LIGHT
				end
			else
				local src = ""
				if type(r.s) == "table" then
					for _, P in ipairs(PASS) do
						if bit32.band(r.m or 0, P.bit) ~= 0 and r.s[P.key] then
							src = string.split(SRC[r.s[P.key]] or "❔", " ")[1]
							if bit32.band(L.mask, P.bit) ~= 0 then break end
						end
					end
				end
				tag = ((r.m or 0) > 0) and (src .. " " .. maskText(r.m or 0):gsub(" %+ ", "+")) or ""
				if active then
					local act = subInfo(r.x)
					local t = {}
					for _, s in ipairs(act) do table.insert(t, s.P.short) end
					tag = (tag ~= "" and (tag .. " · ") or "") .. "🔁" .. table.concat(t, "+")
				end
				tagCol = active and C.GREEN_DARK or C.BG_LIGHT
			end
			local subLine = "@" .. tostring(r.n or r.u)
			if kind == "subs" then
				local act, old = subInfo(r.x)
				if #act > 0 then
					local t = {}
					for _, s in ipairs(act) do table.insert(t, s.P.short .. " jusqu'au " .. day(s.t)) end
					subLine ..= "  ·  " .. table.concat(t, " · ")
				elseif #old > 0 then
					subLine ..= "  ·  fini il y a " .. ago(old[1].t)
				end
			else
				subLine ..= ((r.m or 0) > 0) and ("  ·  depuis " .. ago(r.t)) or ""
				if st then subLine ..= "  ·  " .. st end
			end
			lightRow(body, startOrder + 2 + i, r.u, tostring(r.d or r.n or r.u), subLine, tag or "", tagCol, GOLD,
				function() openPlayer(r.u) end)
		end
		if L.matched > #L.rows then
			moreButton(body, L.loading and "⏳ ..." or ("⬇️ Charger plus (" .. fmt(L.matched - #L.rows) .. " restants)"),
				function() loadList(kind, true) end)
		end
	end

	local function renderList(body)
		local L = S.L.list
		sectionLabel(body, 2, "PASS (tous ceux cochés)")
		local r1 = chipRow(body, 3, 5)
		for i, P in ipairs(PASS) do
			local on = bit32.band(L.mask, P.bit) ~= 0
			chip(r1, P.label, on, P.color, function()
				L.mask = on and bit32.band(L.mask, bit32.bnot(P.bit)) or bit32.bor(L.mask, P.bit)
				L.rows = nil ; screen(false)
			end).LayoutOrder = i
		end
		chip(r1, L.exact and "🎯 Exact" or "➕ Au moins", L.exact, GOLD, function()
			L.exact = not L.exact ; L.rows = nil ; screen(false)
		end).LayoutOrder = 9
		sectionLabel(body, 4, "SOURCE")
		local r2 = chipRow(body, 5, 4)
		chip(r2, "Toutes", L.src == nil, C.TURQUOISE, function() L.src = nil ; L.rows = nil ; screen(false) end).LayoutOrder = 0
		for i, k in ipairs(SRC_ORDER) do
			local col = (k == "sub" or k == "subold") and SUBC or C.TURQUOISE
			chip(r2, SRC[k], L.src == k, col, function()
				L.src = (L.src == k) and nil or k ; L.rows = nil ; screen(false)
			end).LayoutOrder = i
		end
		searchBox(body, 6, L)
		renderRows(body, "list", 7)
	end

	------------------------------------------------------------------ 🔁 ABONNEMENTS
	local function renderSubs(body)
		local L = S.L.subs
		sectionLabel(body, 2, "ABONNEMENTS 30 JOURS")
		local r1 = chipRow(body, 3, 4)
		chip(r1, "🟢 Actifs", L.src == "sub", SUBC, function() L.src = "sub" ; L.rows = nil ; screen(false) end).LayoutOrder = 1
		chip(r1, "⌛ Terminés", L.src == "subold", SUBC, function() L.src = "subold" ; L.rows = nil ; screen(false) end).LayoutOrder = 2
		chip(r1, "⚡ x5", L.mask == 4, PASS[3].color, function() L.mask = (L.mask == 4) and 0 or 4 ; L.rows = nil ; screen(false) end).LayoutOrder = 3
		chip(r1, "⚡ x10", L.mask == 8, PASS[4].color, function() L.mask = (L.mask == 8) and 0 or 8 ; L.rows = nil ; screen(false) end).LayoutOrder = 4
		searchBox(body, 4, L)
		if L.src == "sub" then
			sectionLabel(body, 5, "Ceux qui finissent le plus tôt sont en haut (🟠 = moins de 3 jours)")
		else
			sectionLabel(body, 5, "Les plus récemment terminés sont en haut")
		end
		renderRows(body, "subs", 6)
	end

	------------------------------------------------------------------ 🕒 RÉCENTS
	local function renderRecent(body)
		local list = S.data and S.data.recent or {}
		if #list == 0 then
			note(body, 2, "Rien pour l'instant. Les achats en jeu, achats hors jeu détectés, cadeaux, "
				.. "abonnements, octrois admin et retraits apparaîtront ici.", C.TEXT_DIM)
			return
		end
		local shown = math.min(#list, S.recentShown)
		for i = 1, shown do
			local ev = list[i]
			local P
			for _, x in ipairs(PASS) do if x.key == ev.k then P = x end end
			local isSub = ev.s == "sub" or ev.s == "subrenew"
			local tag = (P and P.short or "?") .. " · " .. (SRC[ev.s] or "?")
			local sub = "@" .. tostring(ev.n or ev.u) .. "  ·  il y a " .. ago(ev.t)
			if isSub and tonumber(ev.x) then sub ..= "  ·  jusqu'au " .. day(ev.x) end
			lightRow(body, 1 + i, ev.u, tostring(ev.d or ev.n or ev.u), sub, tag,
				ev.s == "gone" and C.RED_DARK or (isSub and C.GREEN_DARK or C.BG_LIGHT), P and P.color or GOLD,
				function() openPlayer(ev.u) end)
		end
		if #list > shown then
			moreButton(body, "⬇️ Voir plus (" .. (#list - shown) .. ")", function() S.recentShown += 25 ; screen(false) end)
		end
	end

	------------------------------------------------------------------ 🖥️ ÉCRAN
	local previousOpenAction = openAction
	screen = function(reset)
		currentScreen = "multi"
		if reset then
			S.tab = "sum" ; S.recentShown = 25
			S.L.list.rows = nil ; S.L.subs.rows = nil
		end
		local body = buildScreen("⚡ MULTIPLICATEURS", true, GOLD, nil, function()
			S.L.list.rows = nil ; S.L.subs.rows = nil
			loadSummary(false)
			screen(false)
		end)
		acTabBar(body, 0, {
			{ id = "sum",    label = "📊 Résumé" },
			{ id = "list",   label = "📋 Liste" },
			{ id = "subs",   label = "🔁 Abos" },
			{ id = "recent", label = "🕒 Récents" },
			{ id = "vip",    label = "👑 VIP" },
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
		elseif S.tab == "subs" then
			renderSubs(body)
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

	--══════════════════════════════════════════════════════════════════════
	-- 👤 CARTE « ⚡ BOOSTS & ABONNEMENTS » + ⭐ FAVORI dans le profil admin
	--   Appelée à la fin de renderProfile. Tout est lu en arrière-plan : le profil
	--   s'affiche tout de suite, la carte se remplit 1 s après.
	--══════════════════════════════════════════════════════════════════════
	local MULT = { vip = 2, x2 = 2, x5 = 5, x10 = 10 }
	local SRC_LONG = { buy = "🛒 acheté en jeu", site = "🌐 acheté hors du jeu", gift = "🎁 offert (cadeau)",
		admin = "🛠️ donné par un admin", before = "📦 déjà possédé avant le registre", sub = "🔁 abonnement",
		["?"] = "❔ source inconnue" }
	-- 🏷️ ligne de badges ajoutée dans la carte du haut (photo + nom) : boosts permanents + abonnements
	local function headerStrip(hc)
		if typeof(hc) ~= "Instance" or not hc:IsA("Frame") or not hc.Parent then return nil end
		local avSize = IS_MOBILE and 66 or 96
		local ix = 10 + avSize + 12
		local chipH = IS_MOBILE and 18 or 22
		local y = (IS_MOBILE and 62 or 80) + chipH + 4   -- sous le badge ONLINE / BANNED
		hc.Size = UDim2.new(1, 0, 0, y + chipH + 8)
		local strip = Instance.new("Frame")
		strip.Name = "BoostBadges"
		strip.BackgroundTransparency = 1
		strip.Position = UDim2.new(0, ix, 0, y)
		strip.Size = UDim2.new(1, -ix - 8, 0, chipH)
		strip.ClipsDescendants = true
		strip.ZIndex = 13
		strip.Parent = hc
		local ll = Instance.new("UIListLayout")
		ll.FillDirection = Enum.FillDirection.Horizontal
		ll.SortOrder = Enum.SortOrder.LayoutOrder
		ll.Padding = UDim.new(0, 4)
		ll.Parent = strip
		-- plusieurs lignes si les badges ne tiennent pas (téléphone) : la carte grandit avec
		if pcall(function() ll.Wraps = true end) then
			strip.ClipsDescendants = false
			ll:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				local h = math.max(chipH, math.ceil(ll.AbsoluteContentSize.Y))
				strip.Size = UDim2.new(1, -ix - 8, 0, h)
				if hc.Parent then hc.Size = UDim2.new(1, 0, 0, y + h + 8) end
			end)
		end
		return strip
	end
	local function chip(strip, order, text, col)
		local t = Instance.new("TextLabel")
		t.AutomaticSize = Enum.AutomaticSize.X
		t.Size = UDim2.new(0, 0, 0, IS_MOBILE and 18 or 22)   -- hauteur fixe (même sur 2 lignes)
		t.BackgroundColor3 = col:Lerp(Color3.new(0, 0, 0), 0.45)
		t.BorderSizePixel = 0
		t.Font = FONT
		t.Text = text
		t.TextColor3 = C.TEXT_WHITE
		t.TextSize = IS_MOBILE and 9 or 11
		t.LayoutOrder = order
		t.ZIndex = 14
		local pd = Instance.new("UIPadding")
		pd.PaddingLeft = UDim.new(0, 5) ; pd.PaddingRight = UDim.new(0, 5)
		pd.Parent = t
		t.Parent = strip
		corner(t, 5) ; stroke(t, col, 1)
		return t
	end
	economy.ProfileExtras = function(body, profile, hc)
		local uid = tonumber(profile and profile.userId)
		if not uid or not body or not body.Parent then return end
		local strip = headerStrip(hc)
		if strip then chip(strip, 1, "⏳ boosts…", C.TEXT_DIM) end
		-- place en haut du profil (juste sous l'en-tête) : on décale le reste de 2 crans
		for _, c in ipairs(body:GetChildren()) do
			if c:IsA("GuiObject") and c.LayoutOrder >= 2 then c.LayoutOrder += 2 end
		end
		-- ⭐ favori
		local favWrap = Instance.new("Frame")
		favWrap.Size = UDim2.new(1, 0, 0, IS_MOBILE and 34 or 40)
		favWrap.BackgroundTransparency = 1
		favWrap.LayoutOrder = 2
		favWrap.ZIndex = 12
		favWrap.Parent = body
		local Fav = economy.Fav
		local favBtn
		local function paintFav()
			if not favBtn then return end
			local on = Fav and Fav.isFav(uid)
			favBtn.Text = on and "⭐ Dans tes favoris (toucher pour retirer)" or "☆ Ajouter aux favoris"
			favBtn.BackgroundColor3 = on and Color3.fromRGB(150, 115, 20) or C.BG_LIGHT
		end
		favBtn = actionButton(favWrap, { color = C.BG_LIGHT, strokeColor = GOLD, text = "☆ …",
			textSize = IS_MOBILE and 12 or 14, radius = 8, zIndex = 13 })
		if Fav then
			Fav.ensure(function() if favBtn.Parent then paintFav() end end)
			favBtn.MouseButton1Click:Connect(function()
				Fav.toggle(uid, profile.username or profile.name, profile.displayName, function(ok, msg)
					toast(msg, ok)
					if favBtn.Parent then paintFav() end
				end)
			end)
		else
			favBtn.Text = "⭐ Favoris indisponibles"
		end
		paintFav()

		-- ⚡ carte boosts
		local card, rows = statCard(body, 3, "⚡ BOOSTS PERMANENTS & ABONNEMENTS", GOLD)
		statRow(rows, 1, "⏳ Lecture…", "", C.TEXT_DIM)
		task.spawn(function()
			local res, err = call("profile", uid)
			if not res then
				task.wait(1.2)
				res, err = call("profile", uid)
			end
			if not card.Parent then return end
			for _, c in ipairs(rows:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
			if strip then for _, c in ipairs(strip:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end end
			if not res then
				statRow(rows, 1, "⚠️ Lecture impossible", tostring(err), C.ORANGE)
				if strip then chip(strip, 1, "⚠️ boosts illisibles", C.ORANGE) end
				return
			end
			local now = tonumber(res.now) or os.time()
			local passes = type(res.passes) == "table" and res.passes or {}
			local gifted = {}
			for _, m in ipairs(type(res.gifted) == "table" and res.gifted or {}) do gifted[tonumber(m) or -1] = true end
			local recP = type(res.rec) == "table" and type(res.rec.p) == "table" and res.rec.p or {}
			local subE = type(res.sub) == "table" and type(res.sub.e) == "table" and res.sub.e or {}
			local o = 0
			local function row(k, v, col) o += 1 ; statRow(rows, o, k, v, col) end
			local function head(t) o += 1 ; statRow(rows, o, t, "", C.TEXT_DIM) end

			-- calcul du multiplicateur (même règle que le script des points)
			local total, parts, anyPerm = 0, {}, false
			for _, P in ipairs(PASS) do
				if passes[P.key] == true then total += MULT[P.key] ; table.insert(parts, P.short .. " (pass)") ; anyPerm = true end
			end
			if res.vipList == true and passes.vip ~= true then total += 2 ; table.insert(parts, "VIP (admin)") ; anyPerm = true end
			for _, m in ipairs({ 2, 5, 10 }) do
				if gifted[m] then total += m ; table.insert(parts, "x" .. m .. " (offert)") ; anyPerm = true end
			end
			for _, P in ipairs(SUBP) do
				local x = tonumber(subE[tostring(MULT[P.key])])
				local permSame = passes[P.key] == true or gifted[MULT[P.key]]
				if x and x > now and not permSame then total += MULT[P.key] ; table.insert(parts, P.short .. " (abo)") end
			end
			-- 🏷️ badges de la carte du haut : multiplicateur total, chaque boost permanent, abonnements actifs
			if strip then
				local n = 1
				local function add(text, col) n += 1 ; chip(strip, n, text, col) end
				chip(strip, 1, total > 0 and ("⚡ x" .. total) or "⚡ aucun boost", total > 0 and GOLD or C.TEXT_DIM)
				for _, P in ipairs(PASS) do
					if passes[P.key] == true then add("🔒 " .. P.short .. " PERMANENT", P.color) end
				end
				if res.vipList == true and passes.vip ~= true then add("🔒 VIP (admin)", PASS[1].color) end
				for _, P in ipairs(PASS) do
					if P.key ~= "vip" and gifted[MULT[P.key]] then add("🎁 " .. P.short .. " PERMANENT", P.color) end
				end
				if not anyPerm then add("pas de boost permanent", C.TEXT_DIM) end
				for _, P in ipairs(SUBP) do
					local x = tonumber(subE[tostring(MULT[P.key])])
					if x and x > now then add("🔁 " .. P.short .. " abo → " .. os.date("%d/%m", x), SUBC) end
				end
			end
			row("⚡ Multiplicateur (pass + abos)", total > 0 and ("x" .. total) or "x1 (rien)", total > 0 and GOLD or C.TEXT_DIM)
			if #parts > 0 then row("   détail", table.concat(parts, " + "), C.TEXT_GREY) end
			row("🔒 Boost permanent ?", anyPerm and "✅ OUI" or "❌ non", anyPerm and C.GREEN or C.TEXT_DIM)

			head("── 🔒 PASS PERMANENTS ──")
			for _, P in ipairs(PASS) do
				local how = {}
				if passes[P.key] == true then table.insert(how, "gamepass ✅")
				elseif passes[P.key] == nil then table.insert(how, "gamepass ❔") end
				if P.key == "vip" and res.vipList == true and passes.vip ~= true then table.insert(how, "donné par admin ✅") end
				if MULT[P.key] and P.key ~= "vip" and gifted[MULT[P.key]] then table.insert(how, "offert ✅") end
				local e = recP[P.key]
				local has = #how > 0 and not (#how == 1 and how[1] == "gamepass ❔")
				row(P.label, has and table.concat(how, " · ") or "non", has and P.color or C.TEXT_DIM)
				if type(e) == "table" and (e.gp or e.pb or e.vg) and tonumber(e.t) then
					row("   depuis", day(e.t) .. " · " .. (SRC_LONG[e.s or "?"] or tostring(e.s)), C.TEXT_GREY)
				elseif type(e) == "table" and tonumber(e.gone) then
					row("   retiré le", day(e.gone), C.ORANGE)
				end
			end

			head("── 🔁 ABONNEMENTS 30 JOURS ──")
			if not res.subRead then
				row("Abonnements", "lecture impossible (réessaie)", C.ORANGE)
			end
			for _, P in ipairs(SUBP) do
				local x = tonumber(subE[tostring(MULT[P.key])])
				if x and x > now then
					row("🔁 " .. P.short, "🟢 actif · finit dans " .. left(x), SUBC)
					row("   fin le", os.date("%d/%m/%Y %H:%M", x), C.TEXT_GREY)
					local e = recP[P.key]
					if type(e) == "table" and tonumber(e.xs) then row("   période commencée le", day(e.xs), C.TEXT_GREY) end
					if passes[P.key] == true or gifted[MULT[P.key]] then
						row("   ⚠️ ne compte pas", "il a déjà le " .. P.short .. " permanent", C.ORANGE)
					end
				elseif x then
					row("🔁 " .. P.short, "⚫ fini le " .. day(x) .. " (il y a " .. ago(x) .. ")", C.TEXT_GREY)
				else
					row("🔁 " .. P.short, "jamais pris", C.TEXT_DIM)
				end
			end
			local h = type(res.sub) == "table" and type(res.sub.h) == "table" and res.sub.h or {}
			if #h > 0 then
				head("── 🧾 PAIEMENTS D'ABONNEMENT (" .. #h .. ") ──")
				local spent = 0
				for i = #h, 1, -1 do
					local e = h[i]
					if type(e) == "table" then
						spent += tonumber(e.r) or 0
						local who = e.g and ("🎁 offert par " .. tostring(e.g)) or (fmt(tonumber(e.r) or 0) .. " R$")
						row(day(e.t) .. " · x" .. tostring(e.m) .. " · " .. tostring(e.d or 30) .. " j", who,
							e.g and Color3.fromRGB(240, 153, 215) or C.TEXT_WHITE)
					end
				end
				row("💳 Total payé en abonnements", fmt(spent) .. " R$", GOLD)
			end
			if res.online then
				row("🟢 En jeu : bonus offerts + abos vus par le jeu", "+" .. tostring(res.liveExtra or 0), C.GREEN)
			end
		end)
	end
	print("✅ Bloc 18 chargé — ⚡ Multiplicateurs v3")
end)()

--════════════════════════════════════════════════════════════════════════════
-- ⭐ BLOC 18b — FAVORIS   [MultiReg v3]
--   Dans un profil : « ☆ Ajouter aux favoris ». Accueil ▸ 👥 Joueurs ▸ « ⭐ FAVORIS » :
--   la liste (toucher = profil, ✖ = retirer). Enregistré côté serveur (AdminFavorites),
--   séparément pour chaque admin : tu retrouves tes favoris sur tous les serveurs.
--════════════════════════════════════════════════════════════════════════════
;(function()
	local GOLD = Color3.fromRGB(255, 205, 60)
	local F = { list = nil, set = {}, loading = false, waiters = {}, err = nil }
	local function call(action, arg)
		local f = ReplicatedStorage:FindFirstChild("AdminFavorites")
		if not f then return nil, "Script serveur AdminFavorites absent (relance l'installeur)." end
		local ok, res = pcall(function() return f:InvokeServer(action, arg) end)
		if not ok then return nil, tostring(res) end
		if type(res) ~= "table" or not res.ok then return nil, (type(res) == "table" and res.msg) or "réponse invalide" end
		return res
	end
	local function setList(l)
		F.list = type(l) == "table" and l or {}
		F.set = {}
		for _, e in ipairs(F.list) do if tonumber(e.u) then F.set[tonumber(e.u)] = true end end
	end
	local Fav = {}
	function Fav.isFav(uid) return F.set[tonumber(uid) or 0] == true end
	function Fav.ensure(cb)
		if F.list then if cb then task.spawn(cb) end return end
		if cb then table.insert(F.waiters, cb) end
		if F.loading then return end
		F.loading = true
		task.spawn(function()
			local res, err = call("list")
			F.loading = false
			if res then setList(res.list) ; F.err = nil else F.err = err end
			local w = F.waiters ; F.waiters = {}
			for _, f in ipairs(w) do task.spawn(f) end
		end)
	end
	function Fav.toggle(uid, name, dname, cb)
		uid = tonumber(uid)
		if not uid then return end
		local adding = not Fav.isFav(uid)
		task.spawn(function()
			local res, err = call(adding and "add" or "remove", { u = uid, n = name, d = dname })
			if res then setList(res.list) end
			if cb then
				cb(res ~= nil, res and (adding and "⭐ Ajouté aux favoris" or "Retiré des favoris") or ("⚠️ " .. tostring(err)))
			end
		end)
	end
	economy.Fav = Fav

	local screen
	screen = function()
		currentScreen = "favorites"
		local body = buildScreen("⭐ FAVORIS", true, GOLD, nil, function() F.list = nil ; screen() end)
		if not F.list then
			local f = Instance.new("Frame")
			f.Size = UDim2.new(1, 0, 0, 60) ; f.BackgroundColor3 = C.BG_DARK ; f.BorderSizePixel = 0
			f.LayoutOrder = 1 ; f.ZIndex = 11 ; f.Parent = body
			corner(f, 10)
			label(f, { text = F.err and ("⚠️ " .. F.err) or "Chargement…", size = UDim2.fromScale(1, 1),
				color = F.err and C.ORANGE or C.TEXT_GREY, textSize = IS_MOBILE and 12 or 14, wrapped = true, zIndex = 12 })
			F.err = nil
			Fav.ensure(function() if currentScreen == "favorites" and window.Visible then screen() end end)
			return
		end
		sectionLabel(body, 1, #F.list .. " favori(s) · toucher = profil · ✖ = retirer")
		if #F.list == 0 then
			local f = Instance.new("Frame")
			f.Size = UDim2.new(1, 0, 0, IS_MOBILE and 56 or 64) ; f.BackgroundColor3 = C.BG_DARK ; f.BorderSizePixel = 0
			f.LayoutOrder = 2 ; f.ZIndex = 11 ; f.Parent = body
			corner(f, 10)
			label(f, { text = "Aucun favori. Ouvre le profil d'un joueur et touche « ☆ Ajouter aux favoris ».",
				size = UDim2.new(1, -16, 1, 0), position = UDim2.new(0, 8, 0, 0), color = C.TEXT_DIM,
				textSize = IS_MOBILE and 11 or 13, wrapped = true, zIndex = 12 })
		end
		local lightRow = economy.MR_lightRow
		for i, e in ipairs(F.list) do
			local online = game:GetService("Players"):GetPlayerByUserId(tonumber(e.u) or 0) ~= nil
			local row = lightRow(body, 10 + i, e.u, tostring(e.d or e.n or e.u),
				"@" .. tostring(e.n or e.u) .. "  ·  ajouté le " .. os.date("%d/%m/%Y", tonumber(e.at) or 0),
				online and "🟢 sur ce serveur" or "", online and C.GREEN_DARK or C.BG_DARK, GOLD,
				function() openProfileDetail(tostring(e.u), function() screen() end) end)
			local x = Instance.new("TextButton")
			x.AnchorPoint = Vector2.new(1, 0.5)
			x.Position = UDim2.new(1, -(IS_MOBILE and 112 or 154), 0.5, 0)
			x.Size = UDim2.new(0, IS_MOBILE and 28 or 32, 0, IS_MOBILE and 28 or 32)
			x.BackgroundColor3 = C.RED_DARK
			x.BorderSizePixel = 0
			x.Font = FONT
			x.Text = "✖"
			x.TextColor3 = C.TEXT_WHITE
			x.TextSize = IS_MOBILE and 12 or 14
			x.ZIndex = 14
			x.Parent = row
			corner(x, 8)
			x.Activated:Connect(function()
				Fav.toggle(e.u, e.n, e.d, function(ok, msg) toast(msg, ok) ; if currentScreen == "favorites" then screen() end end)
			end)
		end
	end

	table.insert(ACTIONS, { id = "favorites", name = "⭐ FAVORIS", color = GOLD })
	if economy.HOME_TABS and economy.HOME_TABS[1] and type(economy.HOME_TABS[1].ids) == "table" then
		table.insert(economy.HOME_TABS[1].ids, "favorites")   -- onglet 👥 Joueurs
	end
	local previousOpenAction = openAction
	openAction = function(a)
		if a and a.id == "favorites" then screen() return end
		return previousOpenAction(a)
	end
	print("✅ Bloc 18b chargé — ⭐ Favoris")
end)()
