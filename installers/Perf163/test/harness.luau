-- Fausse map Roblox minimale pour tester "apparition part obby" (avant / après Perf163)
local function RUN(SRC)
local now = 0
local sleepers = {}
local task = {}
function task.spawn(f, ...) local co = coroutine.create(f); assert(coroutine.resume(co, ...)); end
function task.wait(t) t = t or 0; table.insert(sleepers, {co = coroutine.running(), at = now + t}); coroutine.yield(); return t end
function task.defer(f, ...) task.spawn(f, ...) end

-- Vector3
local V = {}; V.__index = V
local function v3(x, y, z) return setmetatable({X = x or 0, Y = y or 0, Z = z or 0}, V) end
V.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V.__mul = function(a, b) if type(b) == "number" then return v3(a.X*b, a.Y*b, a.Z*b) end return v3(a.X*b.X, a.Y*b.Y, a.Z*b.Z) end
V.__div = function(a, b) return v3(a.X/b, a.Y/b, a.Z/b) end
V.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
local Vector3 = {new = v3, zero = v3(0,0,0)}

-- Signal
local function Signal()
	local s = {conns = {}}
	function s:Connect(f)
		local c = {f = f, on = true}
		function c:Disconnect() c.on = false end
		table.insert(s.conns, c); return c
	end
	function s:Fire(...) for _, c in ipairs(table.clone(s.conns)) do if c.on then c.f(...) end end end
	function s:count() local n = 0 for _, c in ipairs(s.conns) do if c.on then n += 1 end end return n end
	return s
end

-- Instance
local DESC_CALLS = {n = 0}
local Inst = {}
local function new(class, name, props)
	local o = {_class = class, _children = {}, _parent = nil, Name = name or class,
		ChildAdded = Signal(), DescendantAdded = Signal(), AncestryChanged = Signal(), DescendantRemoving = Signal()}
	for k, v in pairs(props or {}) do o[k] = v end
	return setmetatable(o, Inst)
end
local function descendants(o, out)
	for _, c in ipairs(o._children) do table.insert(out, c); descendants(c, out) end
	return out
end
local methods = {}
function methods:IsA(c)
	if c == "Instance" then return true end
	if c == "BasePart" then return self._class == "Part" end
	return self._class == c
end
function methods:GetChildren() return table.clone(self._children) end
function methods:GetDescendants() if self.Name == "Workspace" then DESC_CALLS.n += 1 end return descendants(self, {}) end
function methods:FindFirstChild(n) for _, c in ipairs(self._children) do if c.Name == n then return c end end return nil end
function methods:IsDescendantOf(a) local p = self._parent while p do if p == a then return true end p = p._parent end return false end
Inst.__index = function(o, k)
	if k == "Parent" then return rawget(o, "_parent") end
	return methods[k]
end
Inst.__newindex = function(o, k, v)
	if k ~= "Parent" then rawset(o, k, v) return end
	local old = rawget(o, "_parent")
	if old then
		for i, c in ipairs(old._children) do if c == o then table.remove(old._children, i) break end end
	end
	rawset(o, "_parent", v)
	local all = descendants(o, {o})
	for _, d in ipairs(all) do d.AncestryChanged:Fire(o, v) end
	if v then
		table.insert(v._children, o)
		v.ChildAdded:Fire(o)
		local p = v
		while p do for _, d in ipairs(all) do p.DescendantAdded:Fire(d) end p = p._parent end
	end
end

local Workspace = new("Workspace", "Workspace")
local hrp = new("Part", "HumanoidRootPart", {Position = v3(1000, 0, 0)})
local char = new("Model", "Char"); hrp.Parent = char
local Players = {LocalPlayer = {Character = char}}
local Heartbeat = Signal()
local TweenService = {Create = function(_, inst, _, goal)
	return {Play = function() for k, v in pairs(goal) do inst[k] = v end end, Cancel = function() end}
end}
local game = {GetService = function(_, n)
	if n == "Players" then return Players elseif n == "TweenService" then return TweenService
	elseif n == "RunService" then return {Heartbeat = Heartbeat} elseif n == "Workspace" then return Workspace end
	error("service " .. n)
end}
local env = setmetatable({game = game, task = task, Vector3 = Vector3, workspace = Workspace,
	TweenInfo = {new = function() return {} end},
	Enum = {EasingStyle = {Back = 1}, EasingDirection = {Out = 1}}}, {__index = _G})
local fn = assert(loadstring(SRC, "apparition"))
setfenv(fn, env)
task.spawn(fn)

local function step(sec)
	local t = 0
	while t < sec do
		now += 0.05; t += 0.05
		Heartbeat:Fire(0.05)
		local ready = {}
		for i = #sleepers, 1, -1 do if sleepers[i].at <= now then table.insert(ready, table.remove(sleepers, i)) end end
		for _, s in ipairs(ready) do assert(coroutine.resume(s.co)) end
	end
end
local function mkModel(at, nParts)
	local m = new("Model", "apparitionpart")
	for i = 1, nParts do new("Part", "P" .. i, {Position = at, Size = v3(4, 1, 4), Transparency = 0}).Parent = m end
	return m
end
return {Workspace = Workspace, new = new, step = step, hrp = hrp, v3 = v3, mkModel = mkModel, DESC = DESC_CALLS}
end
