		local ev = { i = idStr, t = os.time(), u = uid, p = passId, k = "gp", r = meta.p, e = 1 }
		local isNew, first = claim(uid, idStr, meta.p, passId, nil, passId)
		if isNew == false then return end
		if first then ev.f = 1 end
		if isNew and meta.pts then psAdd(uid, "b", meta.pts, meta.p) end
