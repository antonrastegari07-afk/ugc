-- [ChristmasCoin173] étape spéciale : la pièce de Noël 3D (ChristmasCoin.fbx importée avec Import 3D)
-- On la range dans ReplicatedStorage ▸ ChristmasEventAssets ▸ ChristmasCoin (le pass la trouve tout seul).
-- Désinstallation : la pièce retourne dans Workspace ; le dossier est retiré s'il a été créé par l'installeur et qu'il est vide.
local H = {}
local ID = "ChristmasCoin173"
local RS = game:GetService("ReplicatedStorage")

local function findImport()
	-- Import 3D pose le modèle dans Workspace, avec le nom du fichier (ChristmasCoin)
	for _, c in ipairs(workspace:GetChildren()) do
		if c.Name == "ChristmasCoin" and (c:IsA("Model") or c:IsA("BasePart")) then return c end
	end
	return nil
end

local function current()
	local f = RS:FindFirstChild("ChristmasEventAssets")
	return f, f and f:FindFirstChild("ChristmasCoin")
end

function H.precheck(reverse)
	return nil
end

function H.prepare(reverse)
	local f, coin = current()
	local lines = {}
	if reverse then
		if coin and coin:GetAttribute("InstalledBy") == ID then table.insert(lines, "🪙 la pièce de Noël retourne dans Workspace") end
		if f and f:GetAttribute("InstalledBy") == ID then table.insert(lines, "📁 ReplicatedStorage ▸ ChristmasEventAssets retiré s'il est vide") end
		return { installed = (f ~= nil and f:GetAttribute("InstalledBy") == ID) or (coin ~= nil and coin:GetAttribute("InstalledBy") == ID), lines = lines }
	end
	if not f then table.insert(lines, "📁 crée ReplicatedStorage ▸ ChristmasEventAssets") end
	if coin then
		table.insert(lines, "🪙 ChristmasEventAssets ▸ ChristmasCoin existe déjà : gardée telle quelle")
	elseif findImport() then
		table.insert(lines, "🪙 range Workspace ▸ ChristmasCoin dans ReplicatedStorage ▸ ChristmasEventAssets")
	else
		table.insert(lines, "⚠️ pas de ChristmasCoin dans Workspace : fais d'abord Import 3D de ChristmasCoin.fbx (sinon le pass garde la pièce de secours)")
	end
	return { installed = coin ~= nil, lines = lines }
end

function H.apply()
	local out = {}
	local f, coin = current()
	if not f then
		f = Instance.new("Folder")
		f.Name = "ChristmasEventAssets"
		f:SetAttribute("InstalledBy", ID)
		f.Parent = RS
		table.insert(out, "📁 ReplicatedStorage ▸ ChristmasEventAssets créé")
	end
	if coin then
		table.insert(out, "🪙 la pièce était déjà en place")
		return out
	end
	local imp = findImport()
	if not imp then
		table.insert(out, "⚠️ [ERREUR] pas de ChristmasCoin dans Workspace : Import 3D de ChristmasCoin.fbx, puis relance l'installeur")
		return out
	end
	imp:SetAttribute("InstalledBy", ID)
	imp.Parent = f
	table.insert(out, "🪙 pièce de Noël rangée : ReplicatedStorage ▸ ChristmasEventAssets ▸ ChristmasCoin")
	return out
end

function H.revert()
	local out = {}
	local f, coin = current()
	if coin and coin:GetAttribute("InstalledBy") == ID then
		coin:SetAttribute("InstalledBy", nil)
		coin.Parent = workspace
		table.insert(out, "🪙 pièce de Noël remise dans Workspace")
	end
	if f and f:GetAttribute("InstalledBy") == ID and #f:GetChildren() == 0 then
		f:Destroy()
		table.insert(out, "📁 ChristmasEventAssets retiré")
	end
	return out
end

return H
