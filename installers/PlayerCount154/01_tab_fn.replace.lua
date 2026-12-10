	--════════════════════════════════════════════════════════
	-- [PlayerCount154] 👥 ONGLET EN LIGNE : joueurs de TOUS les serveurs (total · PvP · obby · AFK)
	--   + évolution dans le temps. Tout est calculé par le script serveur PlayerCount154.
	--════════════════════════════════════════════════════════
	local ON_RED, ON_GREEN, ON_GREY = Color3.fromRGB(255, 95, 95), Color3.fromRGB(90, 220, 140), Color3.fromRGB(150, 150, 165)
	local function onlineChart(parent, order, cols, title)
		local H = IS_MOBILE and 130 or 170
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, 0, 0, H)
		f.BackgroundColor3 = C.BG_DARK
		f.BorderSizePixel = 0
		f.LayoutOrder = order
		f.ZIndex = 11
		f.Parent = parent
		corner(f, 12) ; stroke(f, C.BORDER_SUBTLE, 1)
		label(f, { text = title, size = UDim2.new(1, -24, 0, 16), position = UDim2.new(0, 12, 0, 6),
			xAlign = Enum.TextXAlignment.Left, color = C.TEXT_GREY, textSize = SM, truncate = true, zIndex = 12 })
		local max = 0
		for _, c in ipairs(cols) do max = math.max(max, tonumber(c.t) or 0) end
		if max <= 0 then
			label(f, { text = "Pas encore de données (1 point toutes les 5 min)", size = UDim2.fromScale(1, 1),
				color = C.TEXT_DIM, textSize = IS_MOBILE and 12 or 15, zIndex = 12 })
			return
		end
		local plot = Instance.new("Frame")
		plot.BackgroundTransparency = 1
		plot.Position = UDim2.new(0, 8, 0, 26)
		plot.Size = UDim2.new(1, -16, 1, -44)
		plot.ZIndex = 12
		plot.Parent = f
		local n = #cols
		local every = math.max(1, math.ceil(n / (IS_MOBILE and 7 or 12)))
		for i, c in ipairs(cols) do
			local col = Instance.new("Frame")
			col.BackgroundTransparency = 1
			col.Size = UDim2.new(1 / n, 0, 1, 0)
			col.Position = UDim2.new((i - 1) / n, 0, 0, 0)
			col.ZIndex = 12
			col.Parent = plot
			-- barre empilée : ⚔️ PvP (bas) · 🧗 obby actif · 💤 AFK (haut)
			local parts = {
				{ v = tonumber(c.p) or 0, color = ON_RED },
				{ v = math.max(0, (tonumber(c.o) or 0) - (tonumber(c.a) or 0)), color = ON_GREEN },
				{ v = tonumber(c.a) or 0, color = ON_GREY },
			}
			local y = 0
			for _, pt in ipairs(parts) do
				if pt.v > 0 then
					local h = pt.v / max
					local bar = Instance.new("Frame")
					bar.AnchorPoint = Vector2.new(0.5, 1)
					bar.Position = UDim2.new(0.5, 0, 1 - y, 0)
					bar.Size = UDim2.new(0.66, 0, h, 0)
					bar.BackgroundColor3 = pt.color
					bar.BorderSizePixel = 0
					bar.ZIndex = 13
					bar.Parent = col
					y += h
				end
			end
			if i % every == 0 or i == 1 or i == n then
				label(col, { text = c.l or "", size = UDim2.new(1, 16, 0, 12), position = UDim2.new(0.5, 0, 1, 3),
					anchor = Vector2.new(0.5, 0), color = C.TEXT_DIM, textSize = IS_MOBILE and 8 or 9, zIndex = 15 })
			end
		end
	end

	local function renderOnline(body, order0)
		local order = order0
		local function nextO() order += 1 return order end
		ST.op = ST.op or 1
		chips(body, nextO(), PERIODS, ST.op, BLUE_D, function(id) ST.op = id ; ST.redraw() end)
		if not ReplicatedStorage:FindFirstChild("AdminPlayerCount_Get") then
			statusNote(body, nextO(), "⚠️ Le script serveur PlayerCount154 n'est pas installé.", C.RED)
			return
		end
		local loading = statusNote(body, nextO(), "⏳ Chargement…")
		fetchFrom("AdminPlayerCount_Get", ST.op, "online" .. ST.op, 30, function(res, err)
			if not loading.Parent then return end
			loading:Destroy()
			if not res then statusNote(body, nextO(), "⚠️ " .. tostring(err), C.RED) return end
			local L = res.live or {}
			local c1 = card(body, nextO(), "👥 En ce moment (tous les serveurs)", BLUE)
			tiles(c1, 1, {
				{ value = sep(L.t), label = "joueurs en ligne", color = C.TEXT_WHITE },
				{ value = sep(L.p), label = "⚔️ en PvP · " .. pct(L.p, L.t), color = ON_RED },
				{ value = sep(L.o), label = "🧗 dans l'obby · " .. pct(L.o, L.t), color = ON_GREEN },
				{ value = sep(L.a), label = "💤 AFK · " .. pct(L.a, L.t), color = ON_GREY },
			})
			label(c1, { text = sep(L.s) .. " serveur(s) actif(s) · mis à jour chaque minute", size = UDim2.new(1, 0, 0, 14),
				xAlign = Enum.TextXAlignment.Left, color = C.TEXT_DIM, textSize = SM, zIndex = 12 }).LayoutOrder = 2

			local P = res.period or {}
			local c2 = card(body, nextO(), ST.op == 1 and "📈 Aujourd'hui (moyenne)" or ("📈 Sur " .. ST.op .. " jours (moyenne)"), GREEN)
			tiles(c2, 1, {
				{ value = sep(P.t), label = "joueurs en moyenne", color = C.TEXT_WHITE },
				{ value = sep(P.pk), label = "pic de joueurs", color = GOLD },
				{ value = pct(P.p, P.t), label = "⚔️ part du PvP", color = ON_RED },
				{ value = pct(P.a, P.t), label = "💤 part d'AFK", color = ON_GREY },
			})
			onlineChart(body, nextO(), res.cols or {}, ST.op == 1 and "Joueurs par heure (moyenne)" or "Joueurs par jour (moyenne)")
			legend(body, nextO(), {
				{ color = ON_RED, label = "⚔️ PvP" }, { color = ON_GREEN, label = "🧗 Obby" }, { color = ON_GREY, label = "💤 AFK (dans l'obby)" },
			})
			help(body, nextO(), "online", "Chaque serveur envoie son compte chaque minute ; toutes les 5 min un point d'historique "
				.. "est enregistré pour tout le jeu. AFK = dans l'obby et rien touché depuis 2 min (ou arrivé par un reload AFK sans rien toucher depuis). "
				.. "Les jours suivent l'heure de Montréal (comme 💸 REVENUS). L'historique commence à l'installation.")
			if res.studio then statusNote(body, nextO(), "🧪 Studio : seulement ce serveur, rien n'est enregistré.", C.TEXT_DIM) end
		end)
	end

	--════════════════════════════════════════════════════════
	-- 🖥️ L'ÉCRAN
	--════════════════════════════════════════════════════════
	local screenStats
