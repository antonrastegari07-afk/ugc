	r = math.max(0, math.floor(r))
	if not isAd and r <= 0 then return end
	-- [RevenueFix153] membre Plus/Premium : on remet la réduction que Roblox paie au créateur
	if not est and not isAd and meta then
		r = RealPrice.product(uid, r, meta.p)
		PriceRatio.note(uid, r, meta.p)
	end
