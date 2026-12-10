	for _, d in ipairs(NpcScan.list()) do   -- [Perf152] seulement les PNJ (avant : toute la map)
		if d:IsA("Model") then
			local key = nil