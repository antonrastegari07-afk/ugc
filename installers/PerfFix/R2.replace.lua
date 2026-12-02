	for i, e in ipairs(list) do
		if i % 5000 == 0 then task.wait() end   -- ⚡ [PerfFix v1] réparti sur plusieurs images
		local m = tonumber(e.m) or 0
		if m > 0 then
			snap.total += 1
