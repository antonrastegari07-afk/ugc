_G.SafeTeleport = safeTeleport
-- [ReloadSafe152] téléport « posé sur le sol réel » d'une part (checkpoint…) pour les autres scripts
_G.SafeTeleportToPart = function(character, part)
	if not character or typeof(part) ~= "Instance" or not part.Parent then return false end
	local cf, hasFloor = floorTarget(character, part)
	return safeTeleport(character, cf, hasFloor == true)
end