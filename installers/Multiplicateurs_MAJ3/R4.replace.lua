	elseif action == "list" then
		if not rl(player.UserId, "l", 0.5) then return { ok = false, msg = "trop rapide" } end
		a = type(a) == "table" and a or {}
		local need = math.clamp(math.floor(tonumber(a.mask) or 0), 0, 15)
		local exact = a.exact == true
		local src = SOURCES[a.src] and a.src or nil
		local q = type(a.q) == "string" and string.lower(string.sub(a.q, 1, 40)) or ""
		local offset = math.clamp(math.floor(tonumber(a.offset) or 0), 0, 1000000)
		local list = readAllEntries(a.fresh == true)
		if not list then return { ok = false, msg = "lecture de l'index impossible, réessaie" } end
		-- [MultiReg v3] « Abonnement » = abonnements ACTIFS (date de fin dans le futur) ;
		--   « Permanent » = pass permanents seulement (toutes sources) ;
		--   « Abonnement fini » = terminés ; « Toutes » = pass permanents + abonnements actifs.
		local t0 = now()
		local out, matched, hits = {}, 0, {}
		for i, e in ipairs(list) do
			if i % 5000 == 0 then task.wait() end
			local m = tonumber(e.m) or 0
			local sm, om = 0, 0
			if type(e.x) == "table" then
				for _, P in ipairs(PASSES) do
					local x = tonumber(e.x[P.key])
					if x and x > t0 then sm = bit32.bor(sm, P.bit) elseif x then om = bit32.bor(om, P.bit) end
				end
			end
			local base
			if src == "sub" then base = sm
			elseif src == "subold" then base = bit32.band(om, bit32.bnot(sm))
			elseif src then base = m
			else base = bit32.bor(m, sm) end
			local okMask = base > 0 and (bit32.band(base, need) == need) and (not exact or base == need)
			if okMask and src and src ~= "sub" and src ~= "subold" and src ~= "perm" then
				okMask = false
				for _, P in ipairs(PASSES) do
					if bit32.band(need == 0 and m or need, P.bit) ~= 0 and bit32.band(m, P.bit) ~= 0
						and type(e.s) == "table" and (e.s[P.key] or "?") == src then
						okMask = true
					end
				end
			end
			if okMask and q ~= "" then
				okMask = (tostring(e.u) == q) or (type(e.n) == "string" and string.find(string.lower(e.n), q, 1, true) ~= nil)
					or (type(e.d) == "string" and string.find(string.lower(e.d), q, 1, true) ~= nil)
			end
			if okMask then
				matched += 1
				hits[matched] = e
			end
		end
		-- tri (seulement si la sélection est raisonnable : pas de pic CPU)
		if matched <= 5000 then
			local function firstX(e, want)   -- date de fin la plus proche (actifs) / la plus récente (finis)
				local best
				if type(e.x) == "table" then
					for _, x in pairs(e.x) do
						x = tonumber(x)
						if x and ((want == "sub" and x > t0) or (want == "subold" and x <= t0)) then
							if not best or (want == "sub" and x < best) or (want == "subold" and x > best) then best = x end
						end
					end
				end
				return best or 0
			end
			if src == "sub" then
				table.sort(hits, function(x, y) return firstX(x, "sub") < firstX(y, "sub") end)       -- finit bientôt d'abord
			elseif src == "subold" then
				table.sort(hits, function(x, y) return firstX(x, "subold") > firstX(y, "subold") end) -- fini récemment d'abord
			else
				table.sort(hits, function(x, y) return (tonumber(x.tl) or 0) > (tonumber(y.tl) or 0) end)
			end
		end
		for i = offset + 1, math.min(matched, offset + 40) do
			local e = hits[i]
			table.insert(out, { u = e.u, n = e.n, d = e.d, m = tonumber(e.m) or 0, s = e.s, t = e.t, tl = e.tl, x = e.x })
		end
		return { ok = true, rows = out, matched = matched, offset = offset, now = t0,
			at = pageCache.at and (os.clock() - pageCache.at) }

	elseif action == "player" then
		if not rl(player.UserId, "p", 0.5) then return { ok = false, msg = "trop rapide" } end
		local uid = tonumber(a)
		if not uid or uid <= 0 or uid ~= math.floor(uid) then return { ok = false, msg = "ID invalide" } end
		local okU, rec = pcall(function() return REG:GetAsync("u_" .. uid) end)
		if not okU then return { ok = false, msg = "lecture impossible" } end
		return { ok = true, rec = rec }

	elseif action == "profile" then
		-- 👤 [MultiReg v3] TOUT sur les boosts d'un joueur (carte « ⚡ BOOSTS » du profil admin) :
		--   gamepass (réponse de Roblox en direct), boosts offerts, VIP donné par un admin,
		--   abonnements (dates de fin + historique des paiements), fiche du registre (sources, dates).
		if not rl(player.UserId, "pf", 1) then return { ok = false, msg = "trop rapide" } end
		local uid = tonumber(a)
		if not uid or uid <= 0 or uid ~= math.floor(uid) then return { ok = false, msg = "ID invalide" } end
		local out = { ok = true, uid = uid, now = now(), passes = {} }
		for _, P in ipairs(PASSES) do out.passes[P.key] = ownsPass(uid, P.id) end   -- nil = Roblox n'a pas répondu
		if _G.PermBoosts and _G.PermBoosts.peek then
			local okP, l = pcall(_G.PermBoosts.peek, uid)
			if okP and type(l) == "table" then out.gifted = l end
		end
		if _G.IsVIP then
			local okV, v = pcall(_G.IsVIP, uid)
			if okV then out.vipList = v == true end
		end
		if budget() >= 10 then
			local okR, r = pcall(function() return REG:GetAsync("u_" .. uid) end)
			if okR then out.rec = r end
			local okT, tp = pcall(function() return TP_STORE:GetAsync("tp_" .. uid) end)
			if okT then
				out.subRead = true
				if type(tp) == "table" then out.sub = { e = tp.e, h = tp.h } end
			end
		end
		local pl = Players:GetPlayerByUserId(uid)
		if pl then
			out.online = true
			local okM, mm = pcall(function()
				return _G.PermBoosts and _G.PermBoosts.getMultiplier and _G.PermBoosts.getMultiplier(uid) or 0
			end)
			if okM then out.liveExtra = mm end   -- boosts offerts + abonnements actifs, vus par le script de points
		end
		return out
	end
