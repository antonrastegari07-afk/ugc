	local shown = false
	local raysWrapper
	-- [ShopLag186] le glow est construit au premier affichage seulement (shop fermé = 0 élément créé).
	-- built : déjà construit une fois ; stale : l'écran a changé pendant qu'il était caché → refaire à l'ouverture.
	-- Hors PlayerGui (SurfaceGui, etc.) : comportement d'avant, construit tout de suite.
	local built, stale = false, false
	local inPG186 = imageLabel:FindFirstAncestorOfClass("PlayerGui") ~= nil
