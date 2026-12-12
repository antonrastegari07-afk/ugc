	if h.FloorMaterial ~= Enum.Material.Air then return true end
	local s = h:GetState()
	if s == Enum.HumanoidStateType.Climbing
