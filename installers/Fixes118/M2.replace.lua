	gun.Parent = folder
	local hl
	if CFG.Outline then   -- [Fixes118] contour noir (1 Highlight local par présentoir, sans remplissage)
		hl = Instance.new("Highlight")
		hl.Name = "Outline"
		hl.FillTransparency = 1
		hl.OutlineColor = CFG.Outline
		hl.OutlineTransparency = 0
		hl.DepthMode = Enum.HighlightDepthMode.Occluded
		hl.Adornee = gun
		hl.Parent = gun
	end

