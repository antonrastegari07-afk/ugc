	-- ⭐ [MultiReg v4] section FAVORIS juste sous la recherche
	if economy.FavSection then pcall(economy.FavSection, body, 1, screenProfile) end
	sectionLabel(body, 3, "ONLINE PLAYERS (tap to view)")
	local listHolder = Instance.new("Frame")
	listHolder.Size = UDim2.new(1, 0, 0, 0)
	listHolder.AutomaticSize = Enum.AutomaticSize.Y
	listHolder.BackgroundTransparency = 1
	listHolder.LayoutOrder = 4
