local lastBounce = {}

-- [Noel179] 🛡️ en l'air : UN seul rebond avant de retoucher le sol (comme chez le client).
--   Sinon un tricheur pourrait enchaîner les rebonds en plein vol et voler sous la tolérance de l'anti-cheat.
--   « Au sol » = pieds à moins de ~9 studs du sol (le saut du salto compte comme au sol).
--   La surveillance du sol ne tourne QUE tant qu'un joueur a utilisé son rebond en l'air (pas de boucle permanente).
local airUsed = {}
local airConn
local airRay = RaycastParams.new()
airRay.FilterType = Enum.RaycastFilterType.Exclude
local function grounded(c)
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local hrp = c and c:FindFirstChild("HumanoidRootPart")
	if not h or not hrp then return true end
	if h.FloorMaterial ~= Enum.Material.Air then return true end
	local s = h:GetState()
	if s == Enum.HumanoidStateType.Climbing or s == Enum.HumanoidStateType.Swimming or h.SeatPart then return true end
	airRay.FilterDescendantsInstances = { c }
	-- le serveur voit le joueur avec un peu de retard : en pleine chute, il compte comme posé un peu plus tôt
	local fall = math.max(0, -hrp.AssemblyLinearVelocity.Y)
	return workspace:Raycast(hrp.Position, Vector3.new(0, -math.min(12 + fall * 0.35, 60), 0), airRay) ~= nil
end
local function watchAir()
	if airConn then return end
	local acc = 0
	airConn = RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.05 then return end
		acc = 0
		for uid in pairs(airUsed) do
			local p = Players:GetPlayerByUserId(uid)
			if not p or not p.Character or grounded(p.Character) then airUsed[uid] = nil end
		end
		if next(airUsed) == nil then airConn:Disconnect() airConn = nil end
	end)
end
