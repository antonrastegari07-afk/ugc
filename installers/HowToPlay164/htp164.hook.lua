-- 📺 [HowToPlay164] pose dans Studio les 2 VRAIS panneaux pub (comme on le ferait à la main) :
--   Workspace ▸ HowToPlayAds164 (Model, streaming « Persistent ») ▸ AdBoardL / AdBoardR
--   Chaque panneau = Part 8,4 × 4,725 studs (16:9) (taille valide Roblox : entre 8 × 4,5 et 32 × 18), très fine et
--   noire (aucun cadre visible) + AdGui sur la face avant, IMAGE seulement (EnableVideoAds = false).
-- Rangés très haut dans le ciel, loin de tout. Le LocalScript « HowToPlay164 » les déplace chez le
-- joueur seulement (local), à côté du How to Play.
local ID = "HowToPlay164"
local NAME = "HowToPlayAds164"
local PARK = Vector3.new(0, 4000, 3000)

local H = {}
function H.precheck(reverse)
	if reverse then return nil end
	local sps = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
	for _, old in ipairs({ { "HowToPlay152", "v152" }, { "HowToPlay153", "v153" }, { "HowToPlay154", "v154" }, { "HowToPlay155", "v155" }, { "HowToPlay156", "v156" }, { "HowToPlay159", "v159" }, { "HowToPlay160", "v160" }, { "HowToPlay161", "v161" }, { "HowToPlay162", "v162" } }) do
		if (sps and sps:FindFirstChild(old[1])) or workspace:FindFirstChild("HowToPlayAds" .. old[1]:sub(-3)) then
			return old[1] .. " (une ancienne version) est installé.\n"
				.. "   Retire-le d'abord :  require(game.ServerStorage.INSTALLERS_" .. old[2] .. "." .. old[1] .. ")(\"uninstall\")\n"
				.. "   puis relance cette commande. Rien n'a été modifié."
		end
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
	part.Size = Vector3.new(8.4, 4.725, 0.1)  -- 16:9 exact, à peine plus que le minimum Roblox (8 × 4,5) : posé près de la caméra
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
	board("AdBoardL", Vector3.new(-14, 0, 0)).Parent = model
	board("AdBoardR", Vector3.new(14, 0, 0)).Parent = model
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
