local function commit(uid, obs)
	if READ_ONLY or type(uid) ~= "number" then return end
	-- [MultiReg v3] • m (masque) = pass PERMANENTS seulement (gamepass, boost offert, VIP admin)
	--               • abonnement = date de fin « x » (actif tant que x est dans le futur, calculé à la lecture :
	--                 un abonnement qui finit pendant que le joueur est hors ligne n'est plus compté)
	--               • « ❌ Retiré » seulement si un pass PERMANENT disparaît (plus de faux retraits)
	local oldMask, newMask, gained, lost, subEv, rec, recheck = 0, 0, {}, {}, {}, nil, {}
	local ok = pcall(function()
		REG:UpdateAsync("u_" .. uid, function(old)
			local changed = false
			gained, lost, subEv, recheck = {}, {}, {}, {}
			local fresh = type(old) ~= "table"
			local r = fresh and { m = 0, p = {}, fs = now() } or old
			r.p = type(r.p) == "table" and r.p or {}
			oldMask = tonumber(r.m) or 0
			local mask, anySub = 0, false
			for _, P in ipairs(PASSES) do
				local o = obs[P.key]
				local e = r.p[P.key]
				local had = type(e) == "table" and (e.gp == true or e.pb == true or e.vg == true)
				if type(o) == "table" and (e ~= nil or next(o) ~= nil) then
					e = type(e) == "table" and e or {}
					for _, f in ipairs({ "gp", "pb", "vg" }) do
						local v = o[f]
						-- ❌ un gamepass qui disparaît doit être CONFIRMÉ par une 2e vérification
						if f == "gp" and v == false and e.gp == true and not obs.confirmed then
							recheck[P.key] = true
							v = nil
						end
						if v ~= nil and (e[f] == true) ~= (v == true) then e[f] = v ; changed = true end
					end
					-- 🔁 abonnement 30 jours : date de fin (+ début de la période en cours)
					local x = tonumber(o.x)
					if x and x > 0 and x ~= tonumber(e.x) then
						local prevX = tonumber(e.x) or 0
						if x > prevX then table.insert(subEv, { k = P.key, x = x, renew = prevX > now() }) end
						if prevX <= now() then e.xs = now() end
						e.x = x
						changed = true
					end
					if e.sb ~= nil then e.sb = nil ; changed = true end   -- ancien champ v2 (oui/non sans date)
					r.p[P.key] = e
				end
				local has = type(e) == "table" and (e.gp == true or e.pb == true or e.vg == true)
				if type(e) == "table" and tonumber(e.x) then anySub = true end
				if has then mask = bit32.bor(mask, P.bit) end
				if has and not had then
					local s = obs.src or "site"
					if s == "site" or s == "before" or s == "sub" then
						-- d'où vient-il ? gamepass = acheté ; PermBoosts = offert ; liste VIP = accordé
						if e.gp ~= true and e.pb == true then s = (s == "before" or fresh) and "before" or "gift"
						elseif e.gp ~= true and e.vg == true then s = (s == "before" or fresh) and "before" or "admin"
						elseif s == "sub" then s = "site"
						elseif fresh then s = "before" end   -- 1re fois qu'on voit ce joueur
					end
					e.t, e.s, e.gone = now(), s, nil
					table.insert(gained, { k = P.key, s = s })
				elseif had and not has and type(e) == "table" then
					e.gone = now()
					table.insert(lost, P.key)
				end
			end
			if obs.name and r.n ~= obs.name then r.n = obs.name ; changed = changed or fresh end
			if obs.dname and r.d ~= obs.dname then r.d = obs.dname end
			if mask ~= oldMask then changed = true end
			if fresh and mask == 0 and not anySub then return nil end   -- rien à enregistrer pour ce joueur
			if not changed then return nil end                         -- rien n'a changé : AUCUNE écriture
			r.m = mask
			r.tl = now()
			newMask = mask
			rec = r
			return r
		end)
	end)
	if ok and next(recheck) then
		task.delay(15, function()
			local o2 = { confirmed = true, src = "gone" }
			for k in pairs(recheck) do o2[k] = { gp = ownsPass(uid, BY_KEY[k].id) } end
			commit(uid, o2)
		end)
	end
	if not ok or not rec then return end
	task.spawn(writeIndex, uid, rec)
	for _, g in ipairs(gained) do
		if CONFIDENT[g.s] then
			task.spawn(pushRecent, { u = uid, n = rec.n, d = rec.d, k = g.k, s = g.s, t = now(), by = obs.by })
		end
	end
	for _, k in ipairs(lost) do
		task.spawn(pushRecent, { u = uid, n = rec.n, d = rec.d, k = k, s = "gone", t = now() })
	end
	if not obs.silent then
		for _, ev in ipairs(subEv) do
			task.spawn(pushRecent, { u = uid, n = rec.n, d = rec.d, k = ev.k, s = ev.renew and "subrenew" or "sub",
				x = ev.x, t = now() })
		end
	end
end
