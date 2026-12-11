local H = RUN(SRC)
local W, new, step, v3 = H.Workspace, H.new, H.step, H.v3
local res = {}
local function check(name, cond) table.insert(res, (cond and "PASS " or "FAIL ") .. name) end
-- 1) map de départ : 1 zone + 1 model de 2 pièces
local z1 = new("Part", "partzone1", {Position = v3(0,0,0)}); z1.Parent = W
H.mkModel(v3(0,0,0), 2).Parent = z1
-- (le script a déjà tourné AVANT : on relance l'analyse de départ en le chargeant après ? non : on teste via streaming)
step(1)
local m1 = z1:GetChildren()[1]
local p1 = m1:GetChildren()[1]
check("model arrivé après le démarrage (streaming) : caché", p1.Transparency == 1)
-- 2) joueur loin puis près
step(1); check("loin : reste caché", p1.Transparency == 1)
H.hrp.Position = v3(5,0,0); step(0.5)
check("près : visible", p1.Transparency == 0 and p1.Size == v3(4,1,4))
H.hrp.Position = v3(1000,0,0); step(0.5)
check("reparti : caché + rétréci", p1.Transparency == 1 and p1.Size.X < 1)
-- 3) une pièce arrive plus tard dans le model (streaming)
local late = new("Part", "Late", {Position = v3(0,0,0), Size = v3(2,2,2), Transparency = 0.3}); late.Parent = m1
step(0.3); check("pièce arrivée plus tard : cachée", late.Transparency == 1)
H.hrp.Position = v3(5,0,0); step(0.5)
check("pièce arrivée plus tard : visible près (transparence d'origine 0.3)", late.Transparency == 0.3)
H.hrp.Position = v3(1000,0,0); step(0.5)
-- 4) model sort (streaming) alors qu'il est caché/rétréci, puis revient (même objet)
m1.Parent = nil; step(0.5)
m1.Parent = z1; step(0.5)
H.hrp.Position = v3(5,0,0); step(0.5)
check("model revenu : réapparaît avec sa vraie taille / transparence", p1.Transparency == 0 and p1.Size == v3(4,1,4))
H.hrp.Position = v3(1000,0,0); step(0.5)
-- 5) zone entière sort puis revient
z1.Parent = nil; step(0.5); z1.Parent = W; step(0.5)
check("zone revenue : model caché", p1.Transparency == 1)
check("zone revenue : 1 seule écoute ChildAdded", z1.ChildAdded:count() == 1)
H.hrp.Position = v3(5,0,0); step(0.5)
check("zone revenue : visible près", p1.Transparency == 0)
-- 6) 2e zone créée plus tard
local z2 = new("Part", "PartZone2", {Position = v3(100,0,0)}); z2.Parent = W
local m2 = H.mkModel(v3(100,0,0), 3); m2.Parent = z2; step(0.5)
check("nouvelle zone : cachée", m2:GetChildren()[1].Transparency == 1)
H.hrp.Position = v3(100,0,0); step(0.5)
check("nouvelle zone : visible près", m2:GetChildren()[3].Transparency == 0)
-- 7) 100 secondes de jeu
local before = H.DESC.n
step(100)
table.insert(res, "INFO scans complets de la map pendant 100 s : " .. (H.DESC.n - before) .. " (total depuis le départ : " .. H.DESC.n .. ")")
print(table.concat(res, "\n"))
