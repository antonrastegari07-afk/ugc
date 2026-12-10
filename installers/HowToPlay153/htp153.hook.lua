-- 📺 [HowToPlay153] pose dans Studio les 2 VRAIS panneaux pub (comme on le ferait à la main) :
--   Workspace ▸ HowToPlayAds153 (Model, streaming « Persistent ») ▸ AdBoardL / AdBoardR
--   Chaque panneau = Part 9 × 6,2 studs (taille valide Roblox : entre 8 × 4,5 et 32 × 18), très fine et
--   noire (aucun cadre visible) + AdGui sur la face avant, IMAGE seulement (EnableVideoAds = false).
-- Rangés très haut dans le ciel, loin de tout. Le LocalScript « HowToPlay153 » les déplace chez le
-- joueur seulement (local), à côté du How to Play.
local ID = "HowToPlay153"
local NAME = "HowToPlayAds153"
local PARK = Vector3.new(0, 4000, 3000)

local H = {}
function H.precheck(reverse)
	if reverse then return nil end
	local sps = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
	if (sps and sps:FindFirstChild("HowToPlay152")) or workspace:FindFirstChild("HowToPlayAds152") then
		return "HowToPlay152 (l'ancienne version) est installé.\n"
			.. "   Retire-le d'abord :  require(game.ServerStorage.INSTALLERS_v152.HowToPlay152)(\"uninstall\")\n"
			.. "   puis relance cette commande. Rien n'a été modifié."
	end
	return nil
end
function H.prepare(reverse)
	local m = workspace:FindFirstChild(NAME)
	local mine = m ~= nil and m:GetAttribute("InstalledBy") == ID
	if reverse then return { installed = mine, lines = {} } end
	if m and not mine then
		return { err = "Workspace ▸ " .. NAME .. " existe déjà et n'a pas été créé par cet installeur. Renomme-le, puis relance." }
	end
	if mine then return { installed = true, lines = { "📺 panneaux pub déjà posés (Workspace ▸ " .. NAME .. ")" } } end
	return { lines = { "📺 posera 2 panneaux pub (image) → Workspace ▸ " .. NAME .. " ▸ AdBoardL / AdBoardR" } }
end

local function board(name, offset)
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = Enum.PartType.Block
	part.Size = Vector3.new(9, 6.2084, 0.1)   -- très fine : aucun bord visible
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	part.Color = Color3.fromRGB(0, 0, 0)
	part.CFrame = CFrame.new(PARK + offset)
	local ad = Instance.new("AdGui")
	ad.Name = "AdGui"
	pcall(function() ad.AdShape = Enum.AdShape.HorizontalRectangle end)
	pcall(function() ad.EnableVideoAds = false end)
	pcall(function() ad.Face = Enum.NormalId.Front end)
	ad.Parent = part
	return part
end

function H.apply()
	local model = Instance.new("Model")
	model.Name = NAME
	model:SetAttribute("InstalledBy", ID)
	pcall(function() model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent end)
	board("AdBoardL", Vector3.new(-12, 0, 0)).Parent = model
	board("AdBoardR", Vector3.new(12, 0, 0)).Parent = model
	model.Parent = workspace
	return { "📺 2 panneaux pub posés : Workspace ▸ " .. NAME .. " ▸ AdBoardL / AdBoardR (image, rangés dans le ciel)" }
end

function H.revert()
	local m = workspace:FindFirstChild(NAME)
	if m and m:GetAttribute("InstalledBy") == ID then
		m.Parent = nil
		return { "🗑️ retiré : Workspace ▸ " .. NAME }
	end
	return {}
end

return H
