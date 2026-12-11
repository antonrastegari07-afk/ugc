-- Simulation de l'animation des pièges (StageLag168) : vrai code de 01_anim.replace.lua.
local function V(x, y, z) return setmetatable({ x = x, y = y, z = z }, { __sub = function(a, b) return V(a.x - b.x, a.y - b.y, a.z - b.z) end,
	__index = function(t, k) if k == "Magnitude" then return math.sqrt(t.x ^ 2 + t.y ^ 2 + t.z ^ 2) end end }) end
local CF
CF = function(x) return setmetatable({ x = x, Position = V(x, 0, 0) }, { __index = {
	Lerp = function(a, b, t) return CF(a.x + (b.x - a.x) * t) end,
	ToObjectSpace = function(a, b) return CF(b.x - a.x) end }, __mul = function(a, b) return CF(a.x + b.x) end }) end
local typeof = function(v) if type(v) == "table" and v.Lerp then return "CFrame" end if type(v) == "table" and v.IsA then return "Instance" end return type(v) end
local clock = 0
local os = { clock = function() return clock end }
local rsConn = nil
local RunService = { RenderStepped = { Connect = function(_, f) rsConn = f ; return { Disconnect = function() rsConn = nil end } end } }
local moves, bulkCalls = {}, 0
local workspace = { CurrentCamera = { CFrame = { Position = V(0, 0, 0) } },
	BulkMoveTo = function(_, parts, cfs) bulkCalls += 1 ; for i, p in ipairs(parts) do p.CFrame = cfs[i] ; moves[p] = true end end }
local Enum = { BulkMoveMode = { FireCFrameChanged = 1 } }
local Q = {}
local task = { spawn = function(f, ...) f(...) end, wait = function() end }
local function Model(x)
	local m = { Parent = true, parts = {} }
	function m:IsA() return true end
	for i = 1, 42 do local p = { Parent = true, CFrame = CF(x + i * 0.1) } ; function p:IsA(c) return c == "BasePart" end ; m.parts[i] = p end
	function m:GetPivot() return CF(self.parts[1].CFrame.x) end
	function m:GetDescendants() return self.parts end
	return m
end
local handler
local trapAnimate = { OnClientEvent = { Connect = function(_, f) handler = f end } }
--@@CODE@@
local fails = 0
local function check(c, m) if c then print("OK   " .. m) else fails += 1 print("FAIL " .. m) end end
-- 1) piège proche : animation sur plusieurs images, puis ouverture, une seule boucle d'image
local a, b = Model(10), Model(30)
handler(a, b, CF(10.1), CF(30.1), CF(15), CF(25), 0.4, 2.5)
check(rsConn ~= nil, "piège proche : boucle d'image démarrée")
clock = 0.2 ; rsConn()
check(a.parts[1].CFrame.x > 10.1 and a.parts[1].CFrame.x < 15, "à mi-chemin pendant la fermeture")
clock = 0.45 ; rsConn()
check(math.abs(a.parts[1].CFrame.x - 15) < 1e-6 and math.abs(b.parts[1].CFrame.x - 25) < 1e-6, "fermé exactement sur la cible")
check(rsConn ~= nil, "ouverture enchaînée")
clock = 3.5 ; if rsConn then rsConn() end
check(math.abs(a.parts[1].CFrame.x - 10.1) < 1e-6 and math.abs(a.parts[42].CFrame.x - 14.2) < 1e-6, "rouvert exactement à la position d'origine (toutes les pièces)")
check(rsConn == nil, "boucle d'image arrêtée quand plus rien ne bouge")
-- 2) piège loin : aucune animation, posé directement
workspace.CurrentCamera.CFrame.Position = V(5000, 0, 0)
local c, d = Model(10), Model(30)
bulkCalls = 0
handler(c, d, CF(10.1), CF(30.1), CF(15), CF(25), 0.4, 2.5)
check(rsConn == nil, "piège loin : aucune boucle d'image")
check(math.abs(c.parts[1].CFrame.x - 10.1) < 1e-6, "piège loin : reste / revient à sa place finale (ouvert)")
-- 3) piège pas chargé (streaming) : aucune erreur
local ok = pcall(handler, nil, nil, CF(1), CF(2), CF(3), CF(4), 0.4, 2.5)
check(ok, "piège pas chargé : aucune erreur")
-- 4) caméra qui s'éloigne entre fermeture et ouverture : jamais bloqué fermé
workspace.CurrentCamera.CFrame.Position = V(0, 0, 0)
local e, f = Model(10), Model(30)
handler(e, f, CF(10.1), CF(30.1), CF(15), CF(25), 0.4, 2.5)
clock = 4.0 ; workspace.CurrentCamera.CFrame.Position = V(0, 0, 0)
rsConn()   -- fin de fermeture → ouverture demandée
workspace.CurrentCamera.CFrame.Position = V(5000, 0, 0)
clock = 10 ; if rsConn then rsConn() end
check(math.abs(e.parts[1].CFrame.x - 10.1) < 1e-6, "fin d'animation toujours à la bonne place")
print(fails == 0 and "TOUT OK" or ("ÉCHECS : " .. fails))
