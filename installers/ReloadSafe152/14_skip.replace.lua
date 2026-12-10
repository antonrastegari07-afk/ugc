	-- [ReloadSafe152] posé sur le vrai sol du checkpoint suivant
	if _G.SafeTeleportToPart and tpPart:IsA("BasePart") then return _G.SafeTeleportToPart(character, tpPart) end
	return _G.SafeTeleport(character, tpPart.CFrame * CFrame.new(0, 5, 0))