	local mx = 0
	for day in pairs(rec.claimedSet) do if day > mx then mx = day end end
	if mx > 0 and rec.streak < mx then
		rec.claimedSet = {}
