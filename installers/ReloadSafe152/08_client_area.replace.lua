local function isAreaLoaded(pos, strictFloor)
	local ignore = charactersList()

	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = ignore
	rp.RespectCanCollide = true
	if workspace:Raycast(pos, Vector3.new(0, -RAY_LEN, 0), rp) then return true end
	-- [ReloadSafe152] retour d'AFK : une déco chargée autour ne suffit pas, il faut le SOL
	if strictFloor then return false end
