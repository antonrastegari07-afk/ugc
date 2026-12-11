-- Simulation de HudLayoutClient (version patchée HudTop168) + boutons du haut (même calcul que place()).
local VW, VH, MOBILE, INSET, CORE = 844, 390, true, 58, 222
local function Signal()
	local s = { c = {} }
	function s:Connect(f) table.insert(self.c, f) ; return { Disconnect = function() end } end
	function s:Fire(...) for _, f in ipairs(table.clone(self.c)) do f(...) end end
	return s
end
local Q, D, now = {}, {}, 0
local task = {}
function task.defer(f, ...) table.insert(Q, { f, { ... } }) end
function task.spawn(f, ...) f(...) end
function task.delay(t, f, ...) table.insert(D, { now + t, f, { ... } }) end
local function runAll()
	for _ = 1, 10000 do
		if #Q > 0 then local j = table.remove(Q, 1) ; j[1](table.unpack(j[2]))
		elseif #D > 0 then
			table.sort(D, function(a, b) return a[1] < b[1] end)
			local j = table.remove(D, 1) ; now = math.max(now, j[1]) ; j[2](table.unpack(j[3]))
		else return end
	end
	error("boucle infinie de mises en page")
end
local Vector2 = {}
function Vector2.new(x, y) return setmetatable({ X = x or 0, Y = y or 0 }, { __add = function(a, b) return Vector2.new(a.X + b.X, a.Y + b.Y) end }) end
Vector2.zero = Vector2.new(0, 0)
local UDim2 = {}
function UDim2.new(a, b, c, d) return { X = { Scale = a, Offset = b }, Y = { Scale = c, Offset = d } } end
function UDim2.fromOffset(x, y) return UDim2.new(0, x, 0, y) end
local TweenInfo = { new = function() return {} end }
local Enum = { EasingStyle = { Quad = 1 }, EasingDirection = { Out = 1 } }
local function Obj(class, name, props)
	local o = { ClassName = class, Name = name, _p = {}, _sig = {}, _attr = {}, _kids = {},
		AttributeChanged = Signal(), DescendantAdded = Signal(), ChildAdded = Signal() }
	local mt = {}
	function mt.__index(t, k) return t._p[k] end
	function mt.__newindex(t, k, v)
		local old = t._p[k] ; t._p[k] = v
		if old ~= v and t._sig[k] then t._sig[k]:Fire() end
	end
	setmetatable(o, mt)
	for k, v in pairs(props or {}) do o._p[k] = v end
	function o:GetPropertyChangedSignal(k) self._sig[k] = self._sig[k] or Signal() ; return self._sig[k] end
	function o:GetAttribute(k) return self._attr[k] end
	function o:SetAttribute(k, v)
		local old = self._attr[k] ; self._attr[k] = v
		if old ~= v then
			self.AttributeChanged:Fire(k)
			if self._sig["@" .. k] then self._sig["@" .. k]:Fire() end
		end
	end
	function o:GetAttributeChangedSignal(k) self._sig["@" .. k] = self._sig["@" .. k] or Signal() ; return self._sig["@" .. k] end
	function o:IsA(c)
		if c == "LayerCollector" then return self.ClassName == "ScreenGui" end
		if c == "GuiObject" then return self.ClassName == "Frame" or self.ClassName == "TextButton" end
		if c == "GuiButton" then return self.ClassName == "TextButton" end
		return self.ClassName == c
	end
	function o:FindFirstChild(n) for _, k in ipairs(self._kids) do if k.Name == n then return k end end end
	function o:GetChildren() return table.clone(self._kids) end
	function o:GetDescendants()
		local out = {}
		local function rec(x) for _, k in ipairs(x._kids) do table.insert(out, k) ; rec(k) end end
		rec(self) ; return out
	end
	function o:GetFullName() return self.Name end
	return o
end
local function add(parent, child) table.insert(parent._kids, child) ; child._p.Parent = parent ; parent.ChildAdded:Fire(child) ; parent.DescendantAdded:Fire(child) end

-- ▶ ScreenGuis du bloc du haut / de gauche (ScreenInsets None : origine écran 0,0)
local playerGui = Obj("PlayerGui", "PlayerGui")
local function sg(name, frameName)
	local g = Obj("ScreenGui", name, { Enabled = true, AbsolutePosition = Vector2.new(0, -INSET), AbsoluteSize = Vector2.new(VW, VH) })
	local f = Obj("Frame", frameName, { AnchorPoint = Vector2.new(0, 0), Visible = true })
	add(g, f) ; add(playerGui, g)
	return f
end
local F = {
	obby = sg("Skip Obby", "Frameskiplevel"), stage = sg("# Stage", "Frame"),
	level = sg("Skip Level", "Frameskiplevel"), spin = sg("dailyspin", "Frame"),
}
-- ▶ boutons du haut (TopBarGui) : même calcul que place() patché (HudTop168)
local TB = Obj("ScreenGui", "TopBarGui", { Enabled = true, AbsolutePosition = Vector2.new(0, -INSET), AbsoluteSize = Vector2.new(VW, VH) })
local B = {}
for _, n in ipairs({ "Settings", "EventInfoButton", "HtpToggleButton", "Streak" }) do
	B[n] = Obj("TextButton", n, { Visible = true }) ; add(TB, B[n])
end
local function place()
	local SET_H = MOBILE and 40 or 44
	local BAR_H = MOBILE and 28 or 36
	local WIDE, WIDE_S, GAP, TOP = MOBILE and 80 or 110, MOBILE and 65 or 85, 8, MOBILE and 10 or 12
	local yBig = TOP
	if SET_H < INSET then yBig = math.floor((INSET - SET_H) / 2) end
	local ySmall = yBig + math.floor((SET_H - BAR_H) / 2)
	local cp = tonumber(TB:GetAttribute("HudCompact")) or 0
	local htpW, htpY = (cp >= 1) and SET_H or WIDE, (cp >= 1) and yBig or ySmall
	local stW, stY = (cp >= 2) and SET_H or WIDE_S, (cp >= 2) and yBig or ySmall
	local htpH, stH = (cp >= 1) and SET_H or BAR_H, (cp >= 2) and SET_H or BAR_H
	local function set(b, x, y, w, h) b.AbsolutePosition = Vector2.new(x, y - INSET) ; b.AbsoluteSize = Vector2.new(w, h) end
	if MOBILE then
		set(B.Settings, VW - GAP - SET_H, yBig, SET_H, SET_H)
		set(B.EventInfoButton, VW - GAP - SET_H - GAP - SET_H, yBig, SET_H, SET_H)
		local r = VW - GAP - SET_H - GAP - (SET_H + GAP)
		set(B.HtpToggleButton, r - htpW, htpY, htpW, htpH)
		set(B.Streak, r - htpW - GAP - stW, stY, stW, stH)
	else
		local x0 = CORE + GAP
		set(B.Settings, x0, yBig, SET_H, SET_H)
		set(B.EventInfoButton, x0 + SET_H + GAP, yBig, SET_H, SET_H)
		local x = x0 + SET_H + GAP + SET_H + GAP
		set(B.HtpToggleButton, x, htpY, htpW, htpH)
		set(B.Streak, x + htpW + GAP, stY, stW, stH)
	end
end
TB:GetAttributeChangedSignal("HudCompact"):Connect(function()
	task.defer(function()
		place()
		TB:SetAttribute("HudCompactApplied", tonumber(TB:GetAttribute("HudCompact")) or 0)
	end)
end)
place()
TB:SetAttribute("HudCompactReady", true)
add(playerGui, TB)

local cam = Obj("Camera", "Camera", { ViewportSize = Vector2.new(VW, VH) })
local workspace = Obj("Workspace", "Workspace", { CurrentCamera = cam })
local GuiService = Obj("GuiService", "GuiService", { TopbarInset = { __rect = true, Min = Vector2.new(CORE, 0), Max = Vector2.new(VW, INSET) } })
local function typeof(v) if type(v) == "table" and v.__rect then return "Rect" end return type(v) end
function GuiService:GetGuiInset() return Vector2.new(0, INSET), Vector2.new(0, 0) end
local UserInputService = { TouchEnabled = MOBILE, KeyboardEnabled = not MOBILE }
local TweenService = { Create = function() return { Play = function() end } end }
local LocalPlayer = Obj("Player", "Player") ; function LocalPlayer:WaitForChild() return playerGui end
local Players = { LocalPlayer = LocalPlayer }
local HLmod
local ReplicatedStorage = { WaitForChild = function() return "HL" end }
local game = { GetService = function(_, n)
	return ({ Players = Players, ReplicatedStorage = ReplicatedStorage, UserInputService = UserInputService,
		GuiService = GuiService, TweenService = TweenService })[n]
end }
local function require() return HLmod end
HLmod = (function()
--@@HL@@
end)()
local function warn(...) print("WARN", ...) end
;(function()
--@@CLIENT@@
end)()
runAll()

-- ▶ résultat
local function rectOf(f, top)
	local p, s = f.Position, f.Size
	local x, y, w, h = p.X.Offset, p.Y.Offset, s.X.Offset, s.Y.Offset
	return { x0 = x, y0 = y - (top or 0), x1 = x + w, y1 = y + h }
end
local over = 0
for _, it in ipairs(HLmod.Groups.top.items) do if it.over then over = it.over end end
local st = F.stage.Size.Y.Offset / 101
local R = { rectOf(F.obby), rectOf(F.stage, over * st), rectOf(F.level), rectOf(F.spin) }
local tops = { { x0 = 0, x1 = CORE, y0 = 0, y1 = INSET } }
for _, b in ipairs(TB:GetChildren()) do
	local p, s = b.AbsolutePosition, b.AbsoluteSize
	table.insert(tops, { x0 = p.X, x1 = p.X + s.X, y0 = p.Y + INSET, y1 = p.Y + INSET + s.Y })
end
local function hit(a, b) return a.x0 < b.x1 - 0.5 and b.x0 < a.x1 - 0.5 and a.y0 < b.y1 - 0.5 and b.y0 < a.y1 - 0.5 end
local overlap, inside = false, true
for _, r in ipairs(R) do
	for _, t in ipairs(tops) do if hit(r, t) then overlap = true end end
	if r.x0 < -0.5 or r.x1 > VW + 0.5 or r.y0 < -0.5 then inside = false end
end
local lowTop = 0 ; for _, t in ipairs(tops) do lowTop = math.max(lowTop, t.y1) end
local clusterTop = math.min(R[1].y0, R[2].y0, R[3].y0)
local k = F.stage.Size.X.Offset / (276 * VH / 1080)
print(string.format("RESULT level=%s k=%.2f top=%.0f lowTop=%.0f overlap=%s inside=%s haut=%s stageCx=%.0f/%d spin=%s",
	tostring(TB:GetAttribute("HudCompact") or 0), k, clusterTop, lowTop, tostring(overlap), tostring(inside),
	tostring(clusterTop < lowTop), (R[2].x0 + R[2].x1) / 2, VW // 2, R[4].x0 > R[2].x1 and "droite" or "gauche"))
