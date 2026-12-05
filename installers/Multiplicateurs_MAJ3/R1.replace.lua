local function entryOf(uid, rec)
	-- [MultiReg v3] s = d'où vient chaque pass PERMANENT ; x = date de fin de chaque abonnement 30 jours
	--   (avant : un abonnement entrait dans les pass permanents SANS source → le filtre
	--    « Abonnement » ne trouvait jamais personne, et un abonnement fini restait affiché)
	local src, x = {}, nil
	for k, e in pairs(rec.p or {}) do
		if type(e) == "table" then
			if e.gp or e.pb or e.vg then src[k] = e.s or "?" end
			if tonumber(e.x) then x = x or {} ; x[k] = tonumber(e.x) end
		end
	end
	return { m = rec.m or 0, t = rec.fs, tl = rec.tl, n = rec.n, d = rec.d, s = src, x = x }
end
