		-- [RevenueFix152] prix estimé réellement payé (prix régional), au lieu du plein prix catalogue
		local paid = PriceRatio.estimate(uid, meta.p)
		local ev = { i = idStr, t = os.time(), u = uid, p = passId, k = "gp", r = paid, e = 1 }
		local isNew, first = claim(uid, idStr, paid, passId, nil, passId)
		if isNew == false then return end
		if first then ev.f = 1 end
		if isNew and meta.pts then psAdd(uid, "b", meta.pts, paid) end