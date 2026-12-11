local function findSignLabel()
	-- 1) Cache encore valide ?
	if cachedLabel and cachedLabel.Parent and cachedLabel:IsDescendantOf(currentMapFolder) then
		return cachedLabel
	end
	cachedLabel = nil
