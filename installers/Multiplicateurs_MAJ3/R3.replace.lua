local function computeSnapshot(list)
	local snap = { p = {}, c = {}, s = {}, total = 0, at = now(), sub = {}, subOld = {}, subTotal = 0 }   -- [MultiReg v3] + abonnements
	for _, P in ipairs(PASSES) do snap.p[P.key] = 0 ; snap.s[P.key] = {} end
	local t0 = now()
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
		if type(e.x) == "table" then
			local any = false
			for k, x in pairs(e.x) do
				x = tonumber(x)
				if x and x > t0 then snap.sub[k] = (snap.sub[k] or 0) + 1 ; any = true
				elseif x then snap.subOld[k] = (snap.subOld[k] or 0) + 1 end
			end
			if any then snap.subTotal += 1 end
		end
	end
	return snap
end
