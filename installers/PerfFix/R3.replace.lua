		-- ⚡ [PerfFix v1] filtrage réparti sur plusieurs images, puis tri des SEULS résultats
		local out, matched, hits = {}, 0, {}
		for i, e in ipairs(list) do
			if i % 5000 == 0 then task.wait() end
			local m = tonumber(e.m) or 0
			local okMask = m > 0 and (bit32.band(m, need) == need) and (not exact or m == need)
