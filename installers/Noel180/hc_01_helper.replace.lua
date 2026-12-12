local function humanoidOf(c) return c and c:FindFirstChildOfClass("Humanoid") end
-- [Noel180] « au sol » = Humanoid posé ET une part QUI COLLISIONNE sous les pieds (tes zones CanCollide off ne comptent pas)
local floorRay = RaycastParams.new()
floorRay.FilterType = Enum.RaycastFilterType.Exclude
floorRay.RespectCanCollide = true
floorRay.IgnoreWater = true
local function onFloor(hum)
	if not hum or hum.FloorMaterial == Enum.Material.Air then return false end
	local char = hum.Parent
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return true end
	floorRay.FilterDescendantsInstances = { char, workspace:FindFirstChild("HammerFX_Local") }
	local depth = hrp.Size.Y / 2 + math.max(hum.HipHeight, 2) + 1.5
	return workspace:Spherecast(hrp.Position, 0.9, Vector3.new(0, -depth, 0), floorRay) ~= nil
end
