		viewmodel.Parent = camera
		-- [NewGunsAnim v2] arme animée : bras + arme passent sur des Motor6D animés
		if Extra.GA then pcall(Extra.GA.fpBuilt, viewmodel, vmRoot, handleClone, cfg) end
	end
	-- cache/réaffiche TOUT le perso localement