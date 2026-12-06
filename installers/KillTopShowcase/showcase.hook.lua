-- 🏆 [KillTopShowcase v1] fabrique le MODÈLE D'AFFICHAGE du Mk47 (que de l'image : aucun script,
-- aucune soudure, aucun son), à partir de l'arme déjà fabriquée par NewGunsAnim (v116) :
--   ServerStorage ▸ NewGuns ▸ Mk47 mutant  →  ReplicatedStorage ▸ KillTopShowcase ▸ Mk47 mutant
-- Le client le copie devant chaque panneau des kills (LocalScript « KillTopShowcase »).
local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local ID = "KillTopShowcase"
local FOLDER = "KillTopShowcase"
local GUN = "Mk47 mutant"
local KEEP = { SpecialMesh = true, SurfaceAppearance = true, Decal = true, Texture = true }

local function gunTool()
	local f = SS:FindFirstChild("NewGuns")
	local t = f and f:FindFirstChild(GUN)
	return (t and t:IsA("Tool")) and t or nil
end

local H = {}
function H.precheck(reverse)
	if reverse then return nil end
	if not gunTool() then
		return "ServerStorage ▸ NewGuns ▸ « " .. GUN .. " » introuvable.\n"
			.. "   Installe d'abord la v116 (3 armes animées) :\n"
			.. "   require(game.ServerStorage.INSTALLERS_v116.NewGunsAnim)()\n"
			.. "   puis relance cette commande. Rien n'a été modifié."
	end
	return nil
end

function H.prepare(reverse)
	local f = RS:FindFirstChild(FOLDER)
	local mine = f ~= nil and f:GetAttribute("InstalledBy") == ID
	if reverse then return { installed = mine, lines = {} } end
	if f and not mine then
		return { err = "ReplicatedStorage ▸ " .. FOLDER .. " existe déjà et n'a pas été créé par cet installeur. Renomme-le, puis relance." }
	end
	if mine then return { installed = true, lines = { "🏆 modèle d'affichage déjà fabriqué (ReplicatedStorage ▸ " .. FOLDER .. ")" } } end
	return { lines = { "🏆 fabriquera le modèle d'affichage du Mk47 → ReplicatedStorage ▸ " .. FOLDER .. " ▸ " .. GUN
		.. " (copie des pièces visibles seulement)" } }
end

function H.apply()
	local out = {}
	local ok, err = pcall(function()
		local tool = assert(gunTool(), "arme introuvable")
		local parts = {}
		for _, d in ipairs(tool:GetDescendants()) do
			if d:IsA("BasePart") and d.Transparency < 1 and d.Name ~= "Handle" and d.Name ~= "Flash" then
				table.insert(parts, d)
			end
		end
		assert(#parts > 0, "aucune pièce visible dans l'arme")
		-- boîte englobante dans le repère de l'arme (canon vers -Z, haut = +Y)
		local mn = Vector3.new(math.huge, math.huge, math.huge)
		local mx = -mn
		for _, p in ipairs(parts) do
			local cf, s = p.CFrame, p.Size / 2
			for _, sx in ipairs({ -1, 1 }) do
				for _, sy in ipairs({ -1, 1 }) do
					for _, sz in ipairs({ -1, 1 }) do
						local w = cf * Vector3.new(sx * s.X, sy * s.Y, sz * s.Z)
						mn = Vector3.new(math.min(mn.X, w.X), math.min(mn.Y, w.Y), math.min(mn.Z, w.Z))
						mx = Vector3.new(math.max(mx.X, w.X), math.max(mx.Y, w.Y), math.max(mx.Z, w.Z))
					end
				end
			end
		end
		local center = (mn + mx) / 2
		local model = Instance.new("Model")
		model.Name = GUN
		for _, p in ipairs(parts) do
			local c = p:Clone()
			for _, ch in ipairs(c:GetChildren()) do
				if not KEEP[ch.ClassName] then ch:Destroy() end
			end
			c.CFrame = p.CFrame - center   -- centré sur l'origine
			c.Anchored = true
			c.CanCollide = false
			c.CanQuery = false
			c.CanTouch = false
			c.Massless = true
			c.Parent = model
		end
		local size = mx - mn
		model:SetAttribute("Length", size.Z)
		model:SetAttribute("Width", size.X)
		model:SetAttribute("Height", size.Y)
		local folder = Instance.new("Folder")
		folder.Name = FOLDER
		folder:SetAttribute("InstalledBy", ID)
		folder:SetAttribute("Info", "Modèle d'affichage du Mk47 (présentoirs devant les classements des kills). Sans script.")
		model.Parent = folder
		folder.Parent = RS
		table.insert(out, string.format("[OK] modèle d'affichage : %d pièce(s), longueur %.2f studs", #parts, size.Z))
	end)
	if not ok then table.insert(out, "[ERREUR] modèle d'affichage : " .. tostring(err)) end
	table.insert(out, 1, "🏆 RÉSUMÉ : présentoir du Mk47 " .. (ok and "OK" or "ERREUR"))
	return out
end

function H.revert()
	local out = {}
	local f = RS:FindFirstChild(FOLDER)
	if f and f:GetAttribute("InstalledBy") == ID then
		f.Parent = nil
		table.insert(out, "🗑️ retiré : ReplicatedStorage ▸ " .. FOLDER .. " (Ctrl+Z pour annuler)")
	end
	return out
end

return H
