		out.perm[k] = out.known[k] and ownsPerm(uid, mult) or false
		-- 🧾 [SubPopup v6] ses propres paiements de ce niveau (déjà en mémoire : aucune requête en plus)
		out.hist = out.hist or {}
		local hl = {}
		if d and type(d.h) == "table" then
			for _, e in ipairs(d.h) do
				if type(e) == "table" and tonumber(e.m) == mult then
					table.insert(hl, { t = tonumber(e.t), r = tonumber(e.r) or 0, d = tonumber(e.d), g = e.g and tostring(e.g) or nil })
				end
			end
		end
		out.hist[k] = hl
