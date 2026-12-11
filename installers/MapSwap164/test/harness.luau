-- [MapSwap164] faux arbre Roblox pour MapStage164 (vrai Luau)
local FRAME, perFrame, maxFrame = 0, 0, 0
local LIVE = {}           -- [script] = image où il est arrivé dans le Workspace
local Inst = {}
local methods = {}
local function new(class, name, props)
	local o = setmetatable({ _class = class, _children = {}, Name = name or class }, Inst)
	for k, v in pairs(props or {}) do rawset(o, k, v) end
	return o
end
local ISA = {
	BasePart = { Part = true, MeshPart = true }, LuaSourceContainer = { Script = true, LocalScript = true },
	JointInstance = { Weld = true }, Constraint = { RopeConstraint = true },
}
function methods:IsA(c) return self._class == c or (ISA[c] ~= nil and ISA[c][self._class] == true) end
function methods:GetChildren() return table.clone(self._children) end
function methods:GetDescendants() local out = {} local function r(o) for _, c in ipairs(o._children) do table.insert(out, c); r(c) end end r(self) return out end
function methods:FindFirstChild(n) for _, c in ipairs(self._children) do if c.Name == n then return c end end end
function methods:IsDescendantOf(a) local p = rawget(self, "_parent") while p do if p == a then return true end p = rawget(p, "_parent") end return false end
function methods:Destroy() self.Parent = nil; rawset(self, "_destroyed", true) end
local Workspace = new("Workspace", "Workspace")
local ServerStorage = new("ServerStorage", "ServerStorage")
local function inWorkspace(o) return o == Workspace or o:IsDescendantOf(Workspace) end
Inst.__index = function(o, k) if k == "Parent" then return rawget(o, "_parent") end if k == "ModelStreamingMode" then return rawget(o, "_msm") or "Default" end return methods[k] end
Inst.__newindex = function(o, k, v)
	if k ~= "Parent" then rawset(o, k, v) return end
	local old = rawget(o, "_parent")
	local wasLive = old ~= nil and inWorkspace(old)
	if old then for i, c in ipairs(old._children) do if c == o then table.remove(old._children, i) break end end end
	rawset(o, "_parent", v)
	if v then table.insert(v._children, o) end
	if v and inWorkspace(v) and not wasLive then
		local n = #o:GetDescendants() + 1; perFrame += n; if perFrame > maxFrame then maxFrame = perFrame end
		for _, d in ipairs(o:GetDescendants()) do if d._class == "Script" and LIVE[d] == nil then LIVE[d] = FRAME end end
	end
end
local Enum = { ModelStreamingMode = { Default = "Default", Nonatomic = "Nonatomic", Atomic = "Atomic" } }
local task = { wait = function() FRAME += 1; perFrame = 0 end, spawn = function(f, ...) f(...) end }
local game = {}
function game:GetService(n) if n == "Workspace" then return Workspace end return ServerStorage end
local env = setmetatable({ game = game, task = task, Enum = Enum, Instance = { new = function(c) return new(c) end } }, { __index = getfenv(0) })
local MS = setfenv(loadstring(SRC), env)()
local P_, F_ = 0, 0
local function check(n, ok, info) if ok then P_ += 1 else F_ += 1 end print((ok and "PASS " or "FAIL ") .. n .. "  " .. (info or "")) end
-- construit une map type Nuketown : Map (≈9 600) + JumpPads avec script + panneaux
local function part(parent, name, anchored) local p = new("Part", name, { Anchored = anchored ~= false }); p.Parent = parent; return p end
local function house(parent, name, size)
	local h = new("Model", name); h.Parent = parent
	for i = 1, size do part(h, "P" .. i) end
	return h
end
local function buildMap()
	local m = new("Model", "Nuketown Zombies")
	local map = new("Model", "Map"); map.Parent = m
	for i = 1, 8 do
		local block = new("Model", "House" .. i); block.Parent = map
		for j = 1, 6 do house(block, "Room" .. j, 190) end
	end
	local fence = new("Model", "WhiteFence"); fence.Parent = map
	for i = 1, 60 do house(fence, "F" .. i, 11) end
	-- pièce dangereuse : non ancrée → reste dans le bloc
	local bus = house(map, "Bus", 50); rawset(bus._children[1], "Anchored", false)
	-- soudure vers l'extérieur → reste dans le bloc
	local wl = house(map, "Wall", 40); local w = new("Weld", "W", { Part0 = wl._children[1], Part1 = map._children[1]._children[1]._children[1] }); w.Parent = wl
	-- modèle atomique → jamais découpé
	local at = new("Model", "Atomic"); rawset(at, "_msm", "Atomic"); at.Parent = map
	for i = 1, 3 do house(at, "A" .. i, 300) end
	-- jump pads avec script (hors Map)
	for i = 1, 3 do local jp = house(m, "JumpPad" .. i, 12); new("Script", "JumpScript").Parent = jp end
	local disp = house(m, "display", 120); new("Script", "S").Parent = disp
	return m
end
