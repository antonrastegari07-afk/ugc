local live = new("Folder", "CurrentMap"); live.Parent = Workspace
local map = buildMap()
local all = map:GetDescendants()
local parentOf = {}
for _, d in ipairs(all) do parentOf[d] = d.Parent end
local total = #all + 1
FRAME, perFrame, maxFrame = 0, 0, 0
local ok = MS.place(map, live)
check("pose OK", ok == true)
check("map dans CurrentMap", map.Parent == live)
local same = true
for _, d in ipairs(all) do if d.Parent ~= parentOf[d] then same = false; print("  déplacé :", d.Name) break end end
check("chaque objet à SA place exacte (mêmes objets)", same)
check("aucun objet perdu", #map:GetDescendants() + 1 == total, (#map:GetDescendants() + 1) .. "/" .. total)
check("étalé sur plusieurs images", FRAME >= 10, FRAME .. " images")
check("plus gros paquet d'une image ≤ ~1 300 (avant : " .. total .. " d'un coup)", maxFrame <= 1300, "max " .. maxFrame)
check("dossiers d'attente retirés", Workspace:FindFirstChild("MapStage164_Arriving") == nil and ServerStorage:FindFirstChild("MapStage164_Park") == nil)
-- les scripts arrivent avec le reste (dernière image), PAS en avance : ils voient une map complète
local early = 0
for sc, f in pairs(LIVE) do if f ~= FRAME then early += 1 end end
check("scripts de la map : arrivés à la dernière image seulement", early == 0 and next(LIVE) ~= nil, early .. " en avance")
-- destruction étalée
local old = map
FRAME, perFrame, maxFrame = 0, 0, 0
MS.destroy(old)
check("ancienne map détruite", old.Parent == nil and #live:GetChildren() == 0)
check("destruction étalée", FRAME >= 10, FRAME .. " images")
check("dossier de départ retiré", Workspace:FindFirstChild("MapStage164_Leaving") == nil)
local alive = 0
for _, d in ipairs(all) do if d.Parent and d:IsDescendantOf(Workspace) then alive += 1 end end
check("plus rien de l'ancienne map dans le Workspace", alive == 0, tostring(alive))
-- petite map sans paquet possible (tout scripté) → pose d'un coup, comme avant
local small = new("Model", "Tiny"); local s1 = house(small, "X", 20); new("Script", "S").Parent = s1
check("petite map : pose normale", MS.place(small, live) == true and small.Parent == live and #s1:GetChildren() == 21)
-- en cas d'erreur pendant la pose : la map est quand même complète
local bad = buildMap(); local n0 = #bad:GetDescendants()
local oldWait = task.wait; task.wait = function() error("boom") end
MS.place(bad, live)
task.wait = oldWait
check("erreur pendant la pose : map complète quand même", bad.Parent == live and #bad:GetDescendants() == n0, #bad:GetDescendants() .. "/" .. n0)
print(string.format("== %d PASS / %d FAIL", P_, F_))
