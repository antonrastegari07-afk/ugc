	r = math.max(0, math.floor(r))
	if not isAd and r <= 0 then return end
	if not est and not isAd and meta then PriceRatio.note(uid, r, meta.p) end   -- [RevenueFix152]
