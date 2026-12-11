-- [AimAssist164] faux Roblox minimal pour simuler AimAssistFN (vrai Luau)
local V = {}; V.__index = function(a, k)
	if k == "Magnitude" then return math.sqrt(a.X*a.X + a.Y*a.Y + a.Z*a.Z) end
	if k == "Unit" then local m = math.sqrt(a.X*a.X + a.Y*a.Y + a.Z*a.Z); return setmetatable({X=a.X/m,Y=a.Y/m,Z=a.Z/m}, V) end
	if k == "Dot" then return function(s, b) return s.X*b.X + s.Y*b.Y + s.Z*b.Z end end
end
local function v3(x, y, z) return setmetatable({X = x or 0, Y = y or 0, Z = z or 0}, V) end
V.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V.__mul = function(a, b) return v3(a.X*b, a.Y*b, a.Z*b) end
V.__div = function(a, b) return v3(a.X/b, a.Y/b, a.Z/b) end
local Vector3 = {new = v3}

local CLOCK = 0
local yaw, pitch = 0, 0
local camPos = v3(0, 5, 0)
local function look() return v3(-math.sin(yaw)*math.cos(pitch), math.sin(pitch), -math.cos(yaw)*math.cos(pitch)) end
local cam = {}
setmetatable(cam, {__index = function(_, k) if k == "CFrame" then return {Position = camPos, LookVector = look()} end end})

local function model(name, pos, isPlayer)
	local m = {Name = name}
	m.hum = {Health = 100, MoveDirection = v3(0,0,0)}
	m.torso = {Name = "UpperTorso", Position = pos}
	m.head = {Name = "Head", Position = pos + v3(0, 1.5, 0)}
	function m:FindFirstChildOfClass(c) if c == "Humanoid" then return self.hum end end
	function m:FindFirstChild(n) if n == "UpperTorso" then return self.torso elseif n == "Head" then return self.head end end
	function m:IsA(c) return c == "Model" end
	return m
end
local me = model("Me", v3(0, 3.5, 0)); me.head.Position = camPos
local enemyChar = model("Enemy", v3(0, 4, -30))
local LP = {Character = me, Neutral = true}
local EP = {Character = enemyChar, Neutral = true}
local Players = {LocalPlayer = LP}
function Players:GetPlayers() return {LP, EP} end
function Players:GetPlayerFromCharacter(c) if c == me then return LP elseif c == enemyChar then return EP end end
local CS = {}; function CS:GetTagged() return {} end; function CS:HasTag() return false end
local game = {}; function game:GetService(n) if n == "Players" then return Players end return CS end
local WALL = false
local workspace = {CurrentCamera = cam}; function workspace:Raycast() return WALL and {} or nil end
local env = setmetatable({
	game = game, workspace = workspace, Vector3 = Vector3,
	RaycastParams = {new = function() return {} end}, Enum = {RaycastFilterType = {Exclude = 1}},
	script = {Parent = {WaitForChild = function() error("pas de CombatSettings ici") end}},
	os = {clock = function() return CLOCK end},
}, {__index = getfenv(0)})
local AA = setfenv(loadstring(SRC), env)()

local function angErr()  -- erreur angulaire (deg) viseur → centre du torse ennemi
	local off = (enemyChar.torso.Position - camPos).Unit
	return math.deg(math.acos(math.clamp(look():Dot(off), -1, 1)))
end
local function aimAt(p) local d = (p - camPos).Unit; yaw = math.atan2(-d.X, -d.Z); pitch = math.asin(d.Y) end
local function step(dt, ctx) local dy, dp = AA.Step(dt, ctx); yaw += dy; pitch += dp; CLOCK += dt; return dy, dp end
local PASS, FAIL = 0, 0
local function check(name, ok, info) if ok then PASS += 1 else FAIL += 1 end print((ok and "PASS " or "FAIL ") .. name .. "  " .. (info or "")) end
local function reset(pos) AA.Reset(); enemyChar.torso.Position = pos; enemyChar.head.Position = pos + v3(0,1.5,0); me.hum.MoveDirection = v3(0,0,0); CLOCK += 5 end
