		if S.tab == "saved" then
			-- 🔎 [BanReplay v2] recherche par joueur (ID ou pseudo) et par période
			S.period = S.period or "all"
			local bh = IS_MOBILE and 30 or 36
			local function inputBox(parent, placeholder, value, size, pos)
				local tb = Instance.new("TextBox")
				tb.Size = size
				tb.Position = pos or UDim2.new()
				tb.BackgroundColor3 = C.BG_DARK
				tb.BorderSizePixel = 0
				tb.Font = FONT
				tb.PlaceholderText = placeholder
				tb.PlaceholderColor3 = C.TEXT_DIM
				tb.Text = value or ""
				tb.TextColor3 = C.TEXT_WHITE
				tb.TextSize = IS_MOBILE and 12 or 15
				tb.TextXAlignment = Enum.TextXAlignment.Left
				tb.ClearTextOnFocus = false
				tb.ZIndex = 12
				tb.Parent = parent
				corner(tb, 9) ; stroke(tb, C.BORDER_SUBTLE, 1)
				local sp = Instance.new("UIPadding") ; sp.PaddingLeft = UDim.new(0, 10) ; sp.Parent = tb
				return tb
			end
			local function smallButton(parent, text, color, size, pos, fn)
				local holder = Instance.new("Frame")
				holder.Size = size
				holder.Position = pos
				holder.BackgroundTransparency = 1
				holder.ZIndex = 12
				holder.Parent = parent
				local b = actionButton(holder, { color = color, strokeColor = C.BORDER_BRIGHT, text = text,
					textSize = IS_MOBILE and 11 or 13, radius = 8, zIndex = 13 })
				b.MouseButton1Click:Connect(fn)
			end
			local bw = IS_MOBILE and 84 or 110
			-- ligne 1 : joueur
			local bar = Instance.new("Frame")
			bar.Size = UDim2.new(1, 0, 0, bh)
			bar.BackgroundTransparency = 1
			bar.LayoutOrder = 1
			bar.ZIndex = 11
			bar.Parent = body
			local box = inputBox(bar, "🔎 ID ou pseudo du joueur banni", S.q, UDim2.new(1, -(bw * 2 + 12), 1, 0))
			local function run(q)
				q = string.gsub(string.gsub(q or "", "^%s+", ""), "%s+$", "")
				S.q, S.found, S.foundErr, S.shown = q, nil, nil, 25
				if q ~= "" then
					toast("🔎 Recherche…", true)
					local res, err = call("search", tonumber(q) or q)
					if res then S.found = res else S.foundErr = err end
				end
				if currentScreen == "replays" and window.Visible then screen(false) end
			end
			smallButton(bar, "🔎 Chercher", RED, UDim2.new(0, bw, 1, 0), UDim2.new(1, -(bw * 2 + 6), 0, 0),
				function() task.spawn(run, box.Text) end)
			smallButton(bar, "✖ Effacer", C.BG_LIGHT, UDim2.new(0, bw, 1, 0), UDim2.new(1, -bw, 0, 0),
				function() task.spawn(run, "") end)
			box.FocusLost:Connect(function(enter) if enter then task.spawn(run, box.Text) end end)
			-- ligne 2 : période
			acTabBar(body, 2, {
				{ id = "all", label = "Tout" }, { id = "1", label = "24 h" }, { id = "7", label = "7 jours" },
				{ id = "30", label = "30 jours" }, { id = "range", label = "📅 Dates" },
			}, S.period, RED, function(id) S.period = id ; S.shown = 25 ; screen(false) end)
			if S.period == "range" then
				local rb = Instance.new("Frame")
				rb.Size = UDim2.new(1, 0, 0, bh)
				rb.BackgroundTransparency = 1
				rb.LayoutOrder = 3
				rb.ZIndex = 11
				rb.Parent = body
				local half = UDim2.new(0.5, -(bw / 2 + 6), 1, 0)
				local fromBox = inputBox(rb, "Du JJ/MM/AAAA", S.from, half)
				local toBox = inputBox(rb, "Au JJ/MM/AAAA", S.to, half, UDim2.new(0.5, -(bw / 2) + 0, 0, 0))
				smallButton(rb, "✔ OK", RED, UDim2.new(0, bw, 1, 0), UDim2.new(1, -bw, 0, 0), function()
					S.from, S.to, S.shown = fromBox.Text, toBox.Text, 25
					screen(false)
				end)
			end
			-- filtre
			local function day(s, endOfDay)
				local d, m, y = string.match(s or "", "^%s*(%d%d?)[/%.%-](%d%d?)[/%.%-]?(%d*)%s*$")
				if not d then return nil end
				y = tonumber(y)
				if not y then y = tonumber(os.date("%Y")) elseif y < 100 then y += 2000 end
				local ok, t = pcall(os.time, { year = y, month = tonumber(m), day = tonumber(d),
					hour = endOfDay and 23 or 0, min = endOfDay and 59 or 0, sec = endOfDay and 59 or 0 })
				return ok and t or nil
			end
			local from, to
			if S.period == "range" then
				from, to = day(S.from, false), day(S.to, true)
			elseif S.period ~= "all" then
				from = os.time() - (tonumber(S.period) or 0) * 86400
			end
			local src = S.data.list or {}
			local pool = src
			local q = S.q or ""
			if q ~= "" then
				pool = {}
				local seen, byKey = {}, {}
				for _, e in ipairs(src) do byKey[e.k] = e end
				local ql, qn = string.lower(q), tonumber(q)
				for _, e in ipairs(src) do   -- liste récente : ID exact ou morceau du pseudo
					if (qn and tonumber(e.u) == qn) or string.find(string.lower(tostring(e.n or "")), ql, 1, true)
						or string.find(string.lower(tostring(e.d or "")), ql, 1, true) then
						table.insert(pool, e) ; seen[e.k] = true
					end
				end
				for _, f in ipairs(S.found and S.found.list or {}) do   -- + ses replays plus anciens
					if not seen[f.k] then
						seen[f.k] = true
						table.insert(pool, byKey[f.k] or { k = f.k, u = f.u, at = f.at, n = S.found.name, d = S.found.name,
							reason = "replay plus ancien (hors des 150 derniers)", frames = "?" })
					end
				end
				table.sort(pool, function(x, y) return (tonumber(x.at) or 0) > (tonumber(y.at) or 0) end)
			end
			local list = {}
			for _, e in ipairs(pool) do
				local at = tonumber(e.at) or 0
				if (not from or at >= from) and (not to or at <= to) then table.insert(list, e) end
			end
			local filtered = q ~= "" or S.period ~= "all"
			if S.foundErr then note(body, 4, "⚠️ " .. tostring(S.foundErr), C.ORANGE) end
			if S.period == "range" and (S.from or S.to) and not from and not to then
				note(body, 5, "📅 Dates non reconnues : écris-les comme 25/11/2026 (ou 25/11).", C.ORANGE)
			end
			if filtered then
				note(body, 6, string.format("%d replay(s)%s%s", #list,
					q ~= "" and (" · joueur « " .. q .. " »" .. (S.found and (" (ID " .. tostring(S.found.uid) .. ")") or "")) or "",
					from and (" · du " .. os.date("%d/%m/%Y", from)) or "") .. (to and (" au " .. os.date("%d/%m/%Y", to)) or ""), C.TEXT_GREY)
			end
			if #list == 0 and not filtered then
				note(body, 7, "Aucun replay. Un replay est sauvegardé automatiquement quand l'anti-cheat bannit "
					.. "(ou prive d'UGC) un joueur qu'il enregistrait, ou avec 💾 dans « En cours ».")
			end
			for i = 1, math.min(#list, S.shown) do
				local e = list[i]
				row(body, 10 + i, e.u, string.format("%s  ·  il y a %s", tostring(e.d or e.n or e.u), ago(e.at)),
					string.format("%s · %s · %s images · ID %s", os.date("%d/%m/%Y %H:%M", tonumber(e.at) or 0),
						tostring(e.reason), tostring(e.frames), tostring(e.u)), "▶ Voir", RED,
					function() task.spawn(watch, e.k) end)
			end
			if #list > S.shown then
				row(body, 9999, 1, "…", (#list - S.shown) .. " de plus", "Voir plus", C.BG_LIGHT,
					function() S.shown += 25 ; screen(false) end)
			end
