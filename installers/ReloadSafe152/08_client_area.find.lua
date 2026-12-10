local function isAreaLoaded(pos)
	local ignore = charactersList()

	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = ignore
	rp.RespectCanCollide = true
	if workspace:Raycast(pos, Vector3.new(0, -RAY_LEN, 0), rp) then return true end
