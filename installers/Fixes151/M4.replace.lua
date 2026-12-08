	local function OnUnequipped()
		-- [Fixes151] déjà débranchée à la mort → rien à faire ; une AUTRE arme est déjà en main → on ne
		--   range que NOS objets (jamais la caméra, la visée, les boutons ni le perso de l'arme tenue)
		if Extra.detached then return end
		if Extra.otherActive() then Extra.detach(); Extra.ownCleanup() return end
		if WeaponController.ActiveTool == tool then WeaponController.ActiveTool = nil end
