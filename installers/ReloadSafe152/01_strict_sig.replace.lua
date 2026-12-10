	-- [ReloadSafe152] 3e paramètre strictFloor : le client attend d'avoir VRAIMENT le sol sous les pieds
	--   (utilisé seulement pour le retour d'AFK reload ; les autres téléports ne changent pas)
	safeTeleport = function(character, targetCF, strictFloor)
		if not character or typeof(targetCF) ~= "CFrame" then return false end