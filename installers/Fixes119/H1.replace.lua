	local hl   -- [Fixes119] gardé pour l'allumer seulement de près
	if CFG.Outline then   -- [Fixes118] contour noir (1 Highlight local par présentoir, sans remplissage)
		hl = Instance.new("Highlight")
