	for _, d in ipairs(NpcScan.list()) do   -- [Perf152] seulement les PNJ (avant : toute la map / 3 s)
		if d:IsA("Model") and (d:GetAttribute("NoobNPC") or d.Name == "NoobNPC") then