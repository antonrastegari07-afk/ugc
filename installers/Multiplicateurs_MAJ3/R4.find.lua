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
		-- ⚡ [PerfFix v1] filtrage réparti sur plusieurs images, puis tri des SEULS résultats
		local out, matched, hits = {}, 0, {}
		for i, e in ipairs(list) do
			if i % 5000 == 0 then task.wait() end
			local m = tonumber(e.m) or 0
			local okMask = m > 0 and (bit32.band(m, need) == need) and (not exact or m == need)
			if okMask and src then
				okMask = false
				for _, P in ipairs(PASSES) do
					if bit32.band(need == 0 and m or need, P.bit) ~= 0 and type(e.s) == "table" and e.s[P.key] == src then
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
		-- plus récents d'abord (tri seulement si la sélection est raisonnable : pas de pic CPU)
		if matched <= 5000 then
			table.sort(hits, function(x, y) return (tonumber(x.tl) or 0) > (tonumber(y.tl) or 0) end)
		end
		for i = offset + 1, math.min(matched, offset + 40) do
			local e = hits[i]
			table.insert(out, { u = e.u, n = e.n, d = e.d, m = tonumber(e.m) or 0, s = e.s, t = e.t, tl = e.tl })
		end
		return { ok = true, rows = out, matched = matched, offset = offset, at = pageCache.at and (os.clock() - pageCache.at) }

	elseif action == "player" then
		if not rl(player.UserId, "p", 0.5) then return { ok = false, msg = "trop rapide" } end
		local uid = tonumber(a)
		if not uid or uid <= 0 or uid ~= math.floor(uid) then return { ok = false, msg = "ID invalide" } end
		local okU, rec = pcall(function() return REG:GetAsync("u_" .. uid) end)
		if not okU then return { ok = false, msg = "lecture impossible" } end
		return { ok = true, rec = rec }
	end
