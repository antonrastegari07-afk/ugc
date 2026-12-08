	for g in pairs(hiddenGuis) do if g.Parent then g.Enabled = true end end
	hiddenGuis = {}
	releaseGuis()   -- [Fixes139] interfaces remises exactement comme avant
