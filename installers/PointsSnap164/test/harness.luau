-- [PointsSnap164] faux Roblox : DataStore / OrderedDataStore en mémoire, horloge contrôlée
local NOW = os.time({year = 2027, month = 1, day = 31, hour = 15}) -- (heure locale de la machine de test)
local realTime, realDate = os.time, os.date
local WRITES, ORD_WRITES = 0, 0
local function deep(t) if type(t) ~= "table" then return t end local c = {} for k, v in pairs(t) do c[k] = deep(v) end return c end
local function newStore()
	local st = {data = {}}
	function st:GetAsync(k) return deep(self.data[k]) end
	function st:UpdateAsync(k, f) local v = f(deep(self.data[k])); if v ~= nil then self.data[k] = deep(v); WRITES += 1 end return v end
	function st:SetAsync(k, v) self.data[k] = deep(v); WRITES += 1 end
	function st:RemoveAsync(k) self.data[k] = nil; WRITES += 1 end
	return st
end
local Store, Meta = newStore(), newStore()
local Index = {data = {}}
function Index:SetAsync(k, v) self.data[k] = v; ORD_WRITES += 1 end
function Index:RemoveAsync(k) self.data[k] = nil; ORD_WRITES += 1 end
function Index:GetSortedAsync(asc, n, mn, mx)
	local l = {}
	for k, v in pairs(self.data) do if (not mx or v <= mx) and (not mn or v >= mn) then table.insert(l, {key = k, value = v}) end end
	table.sort(l, function(a, b) return a.value < b.value end)
	local page = {}; for i = 1, math.min(n, #l) do page[i] = l[i] end
	return {GetCurrentPage = function() return page end}
end
local DSS = {}
function DSS:GetDataStore(n) if n == "PointsSnap_v1" then return Store end return Meta end
function DSS:GetOrderedDataStore() return Index end
function DSS:GetRequestBudgetForRequestType() return 999 end
local delayed = {}
local task2 = {
	delay = function(t, f, ...) table.insert(delayed, {f = f, a = {...}}) end,
	spawn = function(f, ...) f(...) end,
	wait = function() end,
}
local function runDelayed() local l = delayed; delayed = {}; for _, d in ipairs(l) do d.f(table.unpack(d.a)) end end
local function signal() local s = {c = {}}; function s:Connect(f) local c = {f = f}; function c:Disconnect() c.f = nil end table.insert(s.c, c) return c end function s:Fire(...) for _, c in ipairs(s.c) do if c.f then c.f(...) end end end return s end
local PlayerAdded = signal()
local Players = {PlayerAdded = PlayerAdded, list = {}}
function Players:GetPlayers() return self.list end
local tempsJoueurs = {}
local function mkPlayer(uid, pts, reb)
	local p = {UserId = uid, Parent = Players, attrs = {}, sig = {}, AncestryChanged = signal()}
	p.ls = {Points = {Value = pts}, Rebirths = {Value = reb or 0}}
	function p:GetAttribute(k) return self.attrs[k] end
	function p:SetAttribute(k, v) self.attrs[k] = v; if self.sig[k] then self.sig[k]:Fire() end end
	function p:GetAttributeChangedSignal(k) self.sig[k] = self.sig[k] or signal(); return self.sig[k] end
	function p:FindFirstChild(n) if n == "leaderstats" then return {FindFirstChild = function(_, m) return p.ls[m] end} end end
	tempsJoueurs[uid] = {base = pts, future = 0}
	return p
end
local G = {tempsJoueurs = tempsJoueurs}
local game = {JobId = "A"}
function game:GetService(n)
	if n == "Players" then return Players elseif n == "DataStoreService" then return DSS end
	return {IsStudio = function() return false end}
end
local env = setmetatable({
	game = game, _G = G, task = task2, warn = function(...) print("WARN", ...) end,
	Enum = {DataStoreRequestType = {SetIncrementAsync = 1}},
	os = {time = function(t) if t then return realTime(t) end return NOW end, date = realDate, clock = os.clock},
	math = setmetatable({random = function(a) return a end}, {__index = math}),
}, {__index = getfenv(0)})
setfenv(loadstring(SRC), env)()
local function day(t) return math.floor(t / 86400) end
local function join(p) table.insert(Players.list, p); PlayerAdded:Fire(p); p:SetAttribute("LoadedAt", NOW); runDelayed() end
local function leave(p) for i, q in ipairs(Players.list) do if q == p then table.remove(Players.list, i) end end p.Parent = nil end
local function advance(days) NOW += days * 86400 end
local P_, F_ = 0, 0
local function check(n, ok, info) if ok then P_ += 1 else F_ += 1 end print((ok and "PASS " or "FAIL ") .. n .. "  " .. (info or "")) end
local function rec(uid) return Store.data["u_" .. uid] end
local function n(uid) local r = rec(uid); return r and #r.s or 0 end
local function ymd(d) return realDate("!%Y-%m-%d", d * 86400) end
