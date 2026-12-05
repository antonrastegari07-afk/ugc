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
				-- 🏷️ [MultiReg v4] le multiplicateur total n'est plus un badge : il est écrit APRÈS LE NOM
				--    (x7.00 vert et penché, comme au-dessus de la tête des joueurs à côté de leurs points)
				pcall(economy.MR_nameMult, hc, profile, total)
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