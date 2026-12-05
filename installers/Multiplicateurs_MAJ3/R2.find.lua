local function commit(uid, obs)
	if READ_ONLY or type(uid) ~= "number" then return end
	local changed, oldMask, newMask, gained, rec, recheck = false, 0, 0, {}, nil, {}
	local ok = pcall(function()
		REG:UpdateAsync("u_" .. uid, function(old)
			changed, gained, recheck = false, {}, {}
			local fresh = type(old) ~= "table"
			local r = fresh and { m = 0, p = {}, fs = now() } or old
			r.p = type(r.p) == "table" and r.p or {}
			oldMask = tonumber(r.m) or 0
			local mask = 0
			for _, P in ipairs(PASSES) do
				local o = obs[P.key]
				local e = r.p[P.key]
				local had = bit32.band(oldMask, P.bit) ~= 0
				if type(o) == "table" then
					e = e or {}
					for _, f in ipairs({ "gp", "pb", "vg", "sb" }) do
						local v = o[f]
						-- ❌ un gamepass qui disparaît doit être CONFIRMÉ par une 2e vérification
						if f == "gp" and v == false and e.gp == true and not obs.confirmed then
							recheck[P.key] = true
							v = nil
						end
						if v ~= nil and (e[f] == true) ~= (v == true) then e[f] = v ; changed = true end
					end
					r.p[P.key] = e
				end
				local has = e ~= nil and (e.gp == true or e.pb == true or e.vg == true or e.sb == true)
				if has then mask = bit32.bor(mask, P.bit) end
				if has and not had then
					local s = obs.src or "site"
					if s == "site" or s == "before" then
						-- d'où vient-il ? gamepass = acheté ; PermBoosts = offert ; liste VIP = accordé
						if e.gp ~= true and e.pb == true then s = (s == "before" or fresh) and "before" or "gift"
						elseif e.gp ~= true and e.vg == true then s = (s == "before" or fresh) and "before" or "admin"
						elseif fresh then s = "before" end   -- 1re fois qu'on voit ce joueur
					end
					e.t, e.s, e.gone = now(), s, nil
					table.insert(gained, { k = P.key, s = s })
				elseif had and not has and e then
					e.gone = now()
				end
			end
			if obs.name and r.n ~= obs.name then r.n = obs.name ; changed = changed or fresh end
			if obs.dname and r.d ~= obs.dname then r.d = obs.dname end
			if mask ~= oldMask then changed = true end
			if fresh and mask == 0 then return nil end      -- rien à enregistrer pour ce joueur
			if not changed then return nil end              -- rien n'a changé : AUCUNE écriture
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
	if oldMask ~= newMask and bit32.band(oldMask, bit32.bnot(newMask)) ~= 0 then
		for _, P in ipairs(PASSES) do
			if bit32.band(oldMask, P.bit) ~= 0 and bit32.band(newMask, P.bit) == 0 then
				task.spawn(pushRecent, { u = uid, n = rec.n, d = rec.d, k = P.key, s = "gone", t = now() })
			end
		end
	end
end
