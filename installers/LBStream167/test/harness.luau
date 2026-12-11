-- Faux Roblox minimal : pièces de board, SurfaceGui copiées dans le PlayerGui, horloge contrôlée
local now = 0
local os = { clock = function() return now end }
local Inst = {}
Inst.__index = Inst
local function new(class, name) return setmetatable({ ClassName = class, Name = name, Parent = nil, kids = {} }, Inst) end
function Inst:IsDescendantOf(a) local p = self.Parent while p do if p == a then return true end p = p.Parent end return false end
function Inst:FindFirstChildOfClass(c) for _, k in ipairs(self.kids) do if k.ClassName == c then return k end end return nil end
function Inst:Destroy() self.Parent = nil; self.destroyed = true end
local Vector2 = { new = function(x, y) return { X = x, Y = y } end }
local Workspace = new("Workspace", "Workspace")
local PlayerGui = new("PlayerGui", "PlayerGui")
local INTERACTIVE, MODERN, TABS = true, false, true
local renders, builds, destroyed = 0, 0, 0
local function renderBoard(b) renders += 1 end
local ctx = { boards = {}, parked = {}, data = { 1, 2, 3 } }

local function mkPart(name)   -- pièce qui (re)arrive du streaming : NOUVELLE instance à chaque fois
	local p = new("Part", name); local sg = new("SurfaceGui", "SG"); sg.Enabled = true; sg.Parent = p
	table.insert(p.kids, sg); p.Parent = Workspace; return p
end

local function initBoard(part)
	local src = part:FindFirstChildOfClass("SurfaceGui")
	if not src then return end
	for _, b in ipairs(ctx.boards) do
		if b.part == part then return end
	end
--@@REUSE@@
	builds += 1   -- construction complète (ce qu'on veut éviter)
	local sg = new("SurfaceGui", "LB_" .. part.Name); sg.Parent = PlayerGui; sg.Adornee = part; sg.Enabled = true
	src.Enabled = false
	local scroll = new("ScrollingFrame", "S"); scroll.Parent = sg
	local b = { part = part, src = src, surfaceGui = sg, scroll = scroll,
		view = { destroy = function() destroyed += 1 end, render = function() renders += 1 end } }
	table.insert(ctx.boards, b)
end

local function cleanup()   -- la boucle de 1 s du LeaderboardCore
	for i = #ctx.boards, 1, -1 do
		local b = ctx.boards[i]
--@@PARK@@
end

local fails = 0
local function check(cond, msg) if cond then print("OK   " .. msg) else fails += 1; print("FAIL " .. msg) end end

-- 1) 2 boards au départ
local a1 = mkPart("PointsLeaderboard"); initBoard(a1)
local k1 = mkPart("KillLeaderboard1"); initBoard(k1)
check(builds == 2, "2 constructions au départ")
local sgA = ctx.boards[1].surfaceGui

-- 2) le joueur s'éloigne : la pièce sort du streaming → board RANGÉ, pas détruit
a1.Parent = nil; now = 1; cleanup()
check(#ctx.boards == 1 and ctx.parked.PointsLeaderboard ~= nil, "board rangé quand la pièce sort")
check(sgA.Enabled == false and sgA.Adornee == nil and sgA.Parent == PlayerGui, "copie éteinte, sans Adornee, gardée")
check(destroyed == 0, "rien détruit")

-- 3) il revient : NOUVELLE pièce, même nom → reprise, 0 construction
local a2 = mkPart("PointsLeaderboard"); now = 5; initBoard(a2)
check(builds == 2, "aucune reconstruction au retour")
check(ctx.boards[#ctx.boards].surfaceGui == sgA and sgA.Adornee == a2 and sgA.Enabled, "même copie rebranchée sur la nouvelle pièce")
check(a2.kids[1].Enabled == false, "SurfaceGui d'origine éteinte")
check(ctx.parked.PointsLeaderboard == nil and renders >= 1, "données réaffichées, plus dans la réserve")

-- 4) retour en moins d'1 s (pas encore rangé par la boucle) : reprise directe aussi
a2.Parent = nil; local a3 = mkPart("PointsLeaderboard"); initBoard(a3)
check(builds == 2 and sgA.Adornee == a3, "reprise directe avant la boucle")
local count = 0 for _, b in ipairs(ctx.boards) do if b.surfaceGui == sgA then count += 1 end end
check(count == 1, "pas de doublon dans la liste")

-- 5) changement de map PvP : KillLeaderboard1 d'une autre map (autre taille) → même copie
k1.Parent = nil; now = 10; cleanup()
local k2 = mkPart("KillLeaderboard1"); k2.kids[1].PixelsPerStud = 35; initBoard(k2)
check(builds == 2, "nouvelle map : pas de reconstruction")
check(ctx.boards[#ctx.boards].surfaceGui.PixelsPerStud == 35, "réglages de la nouvelle SurfaceGui recopiés")

-- 6) rangé et jamais revenu pendant 10 min → libéré
k2.Parent = nil; now = 20; cleanup()
local sgK = ctx.parked.KillLeaderboard1.surfaceGui
now = 700; cleanup()
check(ctx.parked.KillLeaderboard1 == nil and sgK.destroyed and destroyed == 1, "libéré après 10 min")

-- 7) copie détruite par ailleurs → chemin normal (destruction, pas de rangement)
local sgP = ctx.boards[1].surfaceGui; sgP:Destroy(); a3.Parent = nil; cleanup()
check(ctx.parked.PointsLeaderboard == nil and destroyed == 2, "copie morte : pas rangée")
local a4 = mkPart("PointsLeaderboard"); initBoard(a4)
check(builds == 3, "et reconstruite normalement ensuite")

print(fails == 0 and "TOUT OK" or ("ÉCHECS : " .. fails))
