local announced = {}  -- [player] = true tant qu'il est "annoncé dans l'obby"

local function addToZone(player)
	if playersInZone[player] then return end
