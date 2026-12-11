-- [Perf163] AVANT : toute la map était relue toutes les 2 s chez chaque joueur (des dizaines de milliers
--   d'objets) → pic CPU régulier, surtout sur mobile. MAINTENANT : la map est lue UNE fois, puis chaque
--   zone / model est pris quand il apparaît (événements). Même résultat, sans boucle.
local zoneHooked = setmetatable({}, { __mode = "k" })

local function addModel(child: Instance)
	if child:IsA("Model") and child.Name == MODEL_NAME and not models[child] then
		models[child] = buildModel(child)
	end
end

local function hookZone(zone: Instance)
	for _, child in ipairs(zone:GetChildren()) do
		addModel(child)
	end
	if zoneHooked[zone] then return end
	zoneHooked[zone] = true
	zone.ChildAdded:Connect(addModel)
end

local function scanAll()
	for _, d in ipairs(Workspace:GetDescendants()) do
		if isZonePart(d) then
			hookZone(d)
		end
	end
end

scanAll() -- [Perf163] une seule fois
Workspace.DescendantAdded:Connect(function(d)
	if isZonePart(d) then
		hookZone(d)
	end
end)
