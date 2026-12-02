		local out, matched = {}, 0
		for _, e in ipairs(list) do
			local m = tonumber(e.m) or 0
			local okMask = m > 0 and (bit32.band(m, need) == need) and (not exact or m == need)
