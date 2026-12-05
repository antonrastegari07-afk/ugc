local function entryOf(uid, rec)
	local src = {}
	for k, e in pairs(rec.p or {}) do
		if e.gp or e.pb or e.vg then src[k] = e.s end
	end
	return { m = rec.m or 0, t = rec.fs, tl = rec.tl, n = rec.n, d = rec.d, s = src }
end
