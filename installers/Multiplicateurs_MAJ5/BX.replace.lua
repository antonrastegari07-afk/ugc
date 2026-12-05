		-- ⚡ carte boosts   [MultiReg v5] SIMPLE : le total, la liste de ce qu'il a (une ligne par boost,
		--    en mots simples), puis un bouton « Plus d'infos » qui ouvre tout le détail.
		local card, rows = statCard(body, 3, "⚡ BOOSTS", GOLD)
		statRow(rows, 1, "⏳ Lecture…", "", C.TEXT_DIM)
		task.spawn(function()
			local res, err = call("profile", uid)
			if not res then
				task.wait(1.2)
				res, err = call("profile", uid)
			end
			if not card.Parent then return end
			for _, c in ipairs(rows:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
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

			-- 1) Ce qu'il a, en clair (même règle de calcul que le script des points)
			local total, have = 0, {}
			local function has(name, what, col, mult, short)
				if mult then total += mult end
				table.insert(have, { name = name, what = what, col = col, short = short })
			end
			for _, P in ipairs(PASS) do
				if passes[P.key] == true then has(P.short, "à vie · gamepass acheté", P.color, MULT[P.key], P.short .. " à vie") end
			end
			if res.vipList == true and passes.vip ~= true then
				has("VIP", "à vie · donné par un admin", PASS[1].color, 2, "VIP à vie")
			end
			for _, m in ipairs({ 2, 5, 10 }) do
				if gifted[m] then has("x" .. m, "à vie · offert", Color3.fromRGB(240, 153, 215), m, "x" .. m .. " à vie") end
			end
			for _, P in ipairs(SUBP) do
				local x = tonumber(subE[tostring(MULT[P.key])])
				if x and x > now then
					if passes[P.key] == true or gifted[MULT[P.key]] then
						has(P.short, "abonnement (ne compte pas : déjà à vie)", C.TEXT_DIM, nil, nil)
					else
						has(P.short, "abonnement · finit dans " .. left(x), SUBC, MULT[P.key], P.short .. " abo " .. left(x))
					end
				end
			end
			-- 🏷️ multiplicateur écrit après le nom (comme au-dessus de la tête)
			pcall(economy.MR_nameMult, hc, profile, total)
			-- 🏷️ badges du haut : seulement ce qui compte, en très court
			if strip then
				local n = 0
				for _, h in ipairs(have) do
					if h.short then n += 1 ; chip(strip, n, h.short, h.col) end
				end
				if n == 0 then chip(strip, 1, "aucun boost", C.TEXT_DIM) end
			end

			local o = 0
			local function row(k, v, col) o += 1 ; statRow(rows, o, k, v, col) end
			row("Multiplicateur total", total > 0 and ("x" .. total) or "aucun boost", total > 0 and GOLD or C.TEXT_DIM)
			for _, h in ipairs(have) do row("   " .. h.name, h.what, h.col) end
			if #have == 0 then row("   rien", "ni pass, ni abonnement", C.TEXT_DIM) end

			-- 2) « Plus d'infos » : tout le détail, fermé par défaut
			o += 1
			local more = Instance.new("TextButton")
			more.Size = UDim2.new(1, 0, 0, IS_MOBILE and 26 or 30)
			more.BackgroundColor3 = C.BG_LIGHT
			more.BorderSizePixel = 0
			more.AutoButtonColor = true
			more.Font = FONT
			more.TextColor3 = C.TEXT_WHITE
			more.TextSize = IS_MOBILE and 11 or 13
			more.LayoutOrder = o
			more.ZIndex = 14
			more.Parent = rows
			corner(more, 8)
			o += 1
			local det = Instance.new("Frame")
			det.Size = UDim2.new(1, 0, 0, 0)
			det.AutomaticSize = Enum.AutomaticSize.Y
			det.BackgroundTransparency = 1
			det.Visible = economy.boostMoreOpen == true
			det.LayoutOrder = o
			det.ZIndex = 13
			det.Parent = rows
			local dl = Instance.new("UIListLayout")
			dl.Padding = UDim.new(0, 2)
			dl.SortOrder = Enum.SortOrder.LayoutOrder
			dl.Parent = det
			local function paintMore()
				more.Text = det.Visible and "▲ Moins d'infos" or "▼ Plus d'infos (historique, abonnements, paiements)"
			end
			paintMore()
			more.MouseButton1Click:Connect(function()
				det.Visible = not det.Visible
				economy.boostMoreOpen = det.Visible   -- gardé ouvert pour les profils suivants
				paintMore()
			end)
			local d = 0
			local function drow(k, v, col) d += 1 ; statRow(det, d, k, v, col) end
			local function dhead(t) d += 1 ; statRow(det, d, t, "", C.TEXT_DIM) end

			dhead("── 🔒 PASS À VIE ──")
			for _, P in ipairs(PASS) do
				local how = {}
				if passes[P.key] == true then table.insert(how, "gamepass ✅")
				elseif passes[P.key] == nil then table.insert(how, "gamepass ❔") end
				if P.key == "vip" and res.vipList == true and passes.vip ~= true then table.insert(how, "donné par admin ✅") end
				if MULT[P.key] and P.key ~= "vip" and gifted[MULT[P.key]] then table.insert(how, "offert ✅") end
				local e = recP[P.key]
				local ok = #how > 0 and not (#how == 1 and how[1] == "gamepass ❔")
				drow(P.label, ok and table.concat(how, " · ") or "non", ok and P.color or C.TEXT_DIM)
				if type(e) == "table" and (e.gp or e.pb or e.vg) and tonumber(e.t) then
					drow("   depuis", day(e.t) .. " · " .. (SRC_LONG[e.s or "?"] or tostring(e.s)), C.TEXT_GREY)
				elseif type(e) == "table" and tonumber(e.gone) then
					drow("   retiré le", day(e.gone), C.ORANGE)
				end
			end

			dhead("── 🔁 ABONNEMENTS 30 JOURS ──")
			if not res.subRead then
				drow("Abonnements", "lecture impossible (réessaie)", C.ORANGE)
			end
			for _, P in ipairs(SUBP) do
				local x = tonumber(subE[tostring(MULT[P.key])])
				if x and x > now then
					drow("🔁 " .. P.short, "🟢 actif · fin le " .. os.date("%d/%m/%Y %H:%M", x), SUBC)
					local e = recP[P.key]
					if type(e) == "table" and tonumber(e.xs) then drow("   période commencée le", day(e.xs), C.TEXT_GREY) end
				elseif x then
					drow("🔁 " .. P.short, "⚫ fini le " .. day(x) .. " (il y a " .. ago(x) .. ")", C.TEXT_GREY)
				else
					drow("🔁 " .. P.short, "jamais pris", C.TEXT_DIM)
				end
			end
			local h = type(res.sub) == "table" and type(res.sub.h) == "table" and res.sub.h or {}
			if #h > 0 then
				dhead("── 🧾 PAIEMENTS D'ABONNEMENT (" .. #h .. ") ──")
				local spent = 0
				for i = #h, 1, -1 do
					local e = h[i]
					if type(e) == "table" then
						spent += tonumber(e.r) or 0
						local who = e.g and ("🎁 offert par " .. tostring(e.g)) or (fmt(tonumber(e.r) or 0) .. " R$")
						drow(day(e.t) .. " · x" .. tostring(e.m) .. " · " .. tostring(e.d or 30) .. " j", who,
							e.g and Color3.fromRGB(240, 153, 215) or C.TEXT_WHITE)
					end
				end
				drow("💳 Total payé en abonnements", fmt(spent) .. " R$", GOLD)
			end
			if res.online then
				drow("🟢 En jeu : bonus offerts + abos vus par le jeu", "+" .. tostring(res.liveExtra or 0), C.GREEN)
			end
		end)
	end