local function computeSnapshot(list)
	local snap = { p = {}, c = {}, s = {}, total = 0, at = now() }
	for _, P in ipairs(PASSES) do snap.p[P.key] = 0 ; snap.s[P.key] = {} end
	for i, e in ipairs(list) do
		if i % 5000 == 0 then task.wait() end   -- ⚡ [PerfFix v1] réparti sur plusieurs images
		local m = tonumber(e.m) or 0
		if m > 0 then
			snap.total += 1
			snap.c[tostring(m)] = (snap.c[tostring(m)] or 0) + 1
			for _, P in ipairs(PASSES) do
				if bit32.band(m, P.bit) ~= 0 then
					snap.p[P.key] += 1
					local s = (type(e.s) == "table" and e.s[P.key]) or "?"
					snap.s[P.key][s] = (snap.s[P.key][s] or 0) + 1
				end
			end
		end
	end
	return snap
end
