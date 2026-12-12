-- [SantaQuest172] étape spéciale : les 6 cachettes des rennes (Workspace ▸ SantaQuest_ReindeerSpots ▸ Reindeer1…6)
-- Posées autour des Santa du jeu (3 + 3) si le dossier n'existe pas encore. Tu les DÉPLACES ensuite où tu veux.
-- Désinstallation : on enlève seulement les repères que tu n'as pas déplacés (tes cachettes à toi restent).
local H = {}
local FOLDER = "SantaQuest_ReindeerSpots"
local ID = "SantaQuest172"

local function santas()
	local list = {}
	local function ok(m) return m:IsA("Model") and m.Name == "Santa Claus" and m:FindFirstChild("HumanoidRootPart") ~= nil end
	for _, c in ipairs(workspace:GetChildren()) do
		if ok(c) then table.insert(list, c)
		elseif c:IsA("Folder") or c:IsA("Model") then
			for _, g in ipairs(c:GetChildren()) do if ok(g) then table.insert(list, g) end end
		end
	end
	return list
end

function H.precheck(reverse)
	return nil
end

function H.prepare(reverse)
	local f = workspace:FindFirstChild(FOLDER)
	local lines = {}
	if reverse then
		if f and f:GetAttribute("InstalledBy") == ID then table.insert(lines, "🦌 repères des rennes posés par l'installeur : retirés s'ils n'ont pas bougé") end
	else
		if not f then table.insert(lines, "🦌 6 repères de rennes posés autour de Santa : Workspace ▸ " .. FOLDER) end
	end
	return { installed = f ~= nil, lines = lines }
end

function H.apply()
	if workspace:FindFirstChild(FOLDER) then return { "🦌 Workspace ▸ " .. FOLDER .. " existe déjà : gardé tel quel" } end
	local f = Instance.new("Folder")
	f.Name = FOLDER
	f:SetAttribute("InstalledBy", ID)
	local list = santas()
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = list
	local n = 0
	for i = 1, 6 do
		local s = list[((i - 1) % math.max(1, #list)) + 1]
		local base = s and s.HumanoidRootPart.Position or Vector3.new(0, 10, 0)
		local a = i * 2.1
		local d = 28 + (i % 3) * 9
		local x, z = base.X + math.cos(a) * d, base.Z + math.sin(a) * d
		local hit = workspace:Raycast(Vector3.new(x, base.Y + 30, z), Vector3.new(0, -90, 0), rp)
		local y = hit and hit.Position.Y or (base.Y - 3)
		local p = Instance.new("Part")
		p.Name = "Reindeer" .. i
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Size = Vector3.new(3, 0.4, 4)
		p.Color = Color3.fromRGB(80, 200, 110)
		p.Material = Enum.Material.Neon
		p.Transparency = 0.35
		p.CFrame = CFrame.new(x, y + 0.2, z) * CFrame.Angles(0, a + math.pi / 2, 0)
		p:SetAttribute("SpawnPos", p.Position)
		p:SetAttribute("Info", "Cachette d'un renne : déplace-moi (le renne se pose dessus, tourné comme moi, la tête vers l'avant)")
		p.Parent = f
		n += 1
	end
	f.Parent = workspace
	return { ("🦌 %d repères de rennes posés (Workspace ▸ %s) : déplace-les dans tes cachettes"):format(n, FOLDER) }
end

function H.revert()
	local f = workspace:FindFirstChild(FOLDER)
	if not f or f:GetAttribute("InstalledBy") ~= ID then return {} end
	local kept = 0
	for _, p in ipairs(f:GetChildren()) do
		local sp = p:IsA("BasePart") and p:GetAttribute("SpawnPos")
		if typeof(sp) == "Vector3" and (p.Position - sp).Magnitude < 0.05 then p:Destroy() else kept += 1 end
	end
	if kept == 0 then
		f:Destroy()
		return { "🦌 repères des rennes retirés" }
	end
	return { ("🦌 %d repère(s) de renne déplacé(s) par toi : gardé(s) dans Workspace ▸ %s (supprime le dossier à la main si tu veux)"):format(kept, FOLDER) }
end

return H
