-- [SantaReindeer175] étape spéciale : range TON renne (Import 3D de reindeer.glb) comme modèle des rennes de la quête
--  1) Import 3D du fichier du renne dans Workspace (avant de lancer l'installeur)
--  2) l'installeur en fait ServerScriptService ▸ SantaQuest ▸ Assets ▸ Reindeer
--     (l'import lui-même est rangé dans ServerStorage ▸ SantaReindeer175_Import ; un ancien « Reindeer » est mis de côté)
-- Désinstallation : le renne installé est retiré, l'ancien revient, l'import retourne dans Workspace.
local H = {}
local ID = "SantaReindeer175"
local SS = game:GetService("ServerStorage")
local SSS = game:GetService("ServerScriptService")
local KEEP = "SantaReindeer175_Import"
local OLD = "Reindeer_avant175"

local function boneKey(n)
	local s = string.lower(n)
	s = string.gsub(s, "_armature", "")
	s = string.gsub(s, "[^%w]", "")
	return s
end
-- un import de renne = un Model avec les os du fichier (hip, chest, neck, head…)
local function isDeerImport(m)
	if not (m:IsA("Model") or m:IsA("Folder")) then return false end
	local need = { hip = true, chest = true, neck = true, head = true }
	local n = 0
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("Bone") and need[boneKey(d.Name)] then need[boneKey(d.Name)] = nil ; n += 1 end
	end
	return n >= 3
end
local function findImport()
	local keep = SS:FindFirstChild(KEEP)
	local imp = keep and keep:FindFirstChildWhichIsA("Model")
	if imp then return imp, true end
	for _, c in ipairs(workspace:GetChildren()) do
		if isDeerImport(c) then return c, false end
	end
	return nil
end
local function state()
	local sq = SSS:FindFirstChild("SantaQuest")
	local assets = sq and sq:FindFirstChild("Assets")
	local deer = assets and assets:FindFirstChild("Reindeer")
	return sq, assets, deer
end
local function mine(x) return x ~= nil and x:GetAttribute("InstalledBy") == ID end

function H.precheck(reverse)
	if not reverse and not SSS:FindFirstChild("SantaQuest") then
		return "ServerScriptService ▸ SantaQuest introuvable : installe d'abord la quête de Santa (SantaQuest172)"
	end
	return nil
end

function H.prepare(reverse)
	local sq, assets, deer = state()
	local lines = {}
	if reverse then
		if mine(deer) then table.insert(lines, "🦌 SantaQuest ▸ Assets ▸ Reindeer retiré (l'import retourne dans Workspace)") end
		return { installed = mine(deer), lines = lines }
	end
	local imp, stored = findImport()
	if imp then
		table.insert(lines, stored and "🦌 refait SantaQuest ▸ Assets ▸ Reindeer depuis ServerStorage ▸ " .. KEEP
			or ("🦌 SantaQuest ▸ Assets ▸ Reindeer ← Workspace ▸ " .. imp.Name .. " (l'import est rangé dans ServerStorage ▸ " .. KEEP .. ")"))
	else
		table.insert(lines, "⚠️ pas d'import du renne : fais d'abord Import 3D du fichier du renne dans Workspace")
	end
	if deer and not mine(deer) then
		table.insert(lines, "📦 l'ancien Assets ▸ Reindeer est mis de côté : ServerStorage ▸ " .. OLD)
	end
	return { installed = mine(deer), lines = lines }
end

-- copie propre pour le jeu : pas de script, pas de Humanoid, rien de solide (le client l'ancre et l'anime lui-même)
local function makeTemplate(imp)
	local m = imp:Clone()
	if m:IsA("Folder") then
		local mm = Instance.new("Model")
		for _, c in ipairs(m:GetChildren()) do c.Parent = mm end
		m:Destroy()
		m = mm
	end
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("LuaSourceContainer") or d:IsA("Humanoid") or d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
		end
	end
	if not m.PrimaryPart then m.PrimaryPart = m:FindFirstChildWhichIsA("BasePart", true) end
	m.Name = "Reindeer"
	m:SetAttribute("InstalledBy", ID)
	return m
end

function H.apply()
	local out = {}
	local sq, assets, deer = state()
	if not sq then
		table.insert(out, "⚠️ [ERREUR] ServerScriptService ▸ SantaQuest introuvable")
		return out
	end
	local imp = findImport()
	if not imp then
		table.insert(out, "⚠️ [ERREUR] pas d'import du renne : Import 3D du fichier du renne dans Workspace, puis relance l'installeur")
		return out
	end
	if not assets then
		assets = Instance.new("Folder")
		assets.Name = "Assets"
		assets:SetAttribute("InstalledBy", ID)
		assets.Parent = sq
	end
	if deer and mine(deer) then deer:Destroy()
	elseif deer then
		local old = SS:FindFirstChild(OLD)
		if old then old:Destroy() end
		deer.Name = OLD
		deer.Parent = SS
		table.insert(out, "📦 ancien Assets ▸ Reindeer mis de côté : ServerStorage ▸ " .. OLD)
	end
	local tpl = makeTemplate(imp)
	tpl.Parent = assets
	local nb = 0
	for _, d in ipairs(tpl:GetDescendants()) do if d:IsA("Bone") then nb += 1 end end
	if imp.Parent == workspace then
		local keep = SS:FindFirstChild(KEEP)
		if not keep then
			keep = Instance.new("Folder")
			keep.Name = KEEP
			keep:SetAttribute("InstalledBy", ID)
			keep.Parent = SS
		end
		imp:SetAttribute("FromWorkspace", true)
		imp.Parent = keep
	end
	table.insert(out, ("🦌 SantaQuest ▸ Assets ▸ Reindeer installé (%d os : anim de repos jouée par le jeu, contour noir, pattes au sol)"):format(nb))
	return out
end

function H.revert()
	local out = {}
	local sq, assets, deer = state()
	if mine(deer) then deer:Destroy() ; table.insert(out, "🦌 Assets ▸ Reindeer retiré") end
	local old = SS:FindFirstChild(OLD)
	if old and assets and not assets:FindFirstChild("Reindeer") then
		old.Name = "Reindeer"
		old.Parent = assets
		table.insert(out, "📦 l'ancien Reindeer est remis dans SantaQuest ▸ Assets")
	end
	if assets and mine(assets) and #assets:GetChildren() == 0 then assets:Destroy() end
	local keep = SS:FindFirstChild(KEEP)
	if keep then
		for _, c in ipairs(keep:GetChildren()) do
			if c:GetAttribute("FromWorkspace") then
				c:SetAttribute("FromWorkspace", nil)
				c.Parent = workspace
				table.insert(out, "🦌 l'import du renne retourne dans Workspace")
			end
		end
		if mine(keep) and #keep:GetChildren() == 0 then keep:Destroy() end
	end
	return out
end

return H
