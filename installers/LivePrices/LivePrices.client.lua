--════════════════════════════════════════════════════════════════════════════
-- 💎 LIVE PRICES — prix EXACT de chaque bouton d'achat pour CE joueur   [LivePrices v1]
--    📍 LocalScript dans StarterPlayer ▸ StarterPlayerScripts (créé par l'installeur)
--
--  Avant : un script par bouton devinait « Premium = -10 % ». Faux si la vraie réduction
--  est différente (ex. -20 % après plusieurs mois de Premium) ou s'il y a un prix régional.
--  Maintenant : on demande à Roblox le prix de CE pass / produit pour CE joueur
--  (MarketplaceService:GetProductInfo côté client = le prix de sa fenêtre d'achat).
--
--  • les TextLabel de prix portent les attributs LivePriceId / LivePriceType (mis par l'installeur)
--  • 1 seule demande par pass / produit (mémorisée), réessayée si Roblox ne répond pas
--  • tant que le prix n'est pas connu → le texte d'origine (prix de base), jamais un prix inventé
--  • affichage SEULEMENT : le débit est toujours fait par Roblox
--════════════════════════════════════════════════════════════════════════════
local Players = game:GetService("Players")
local MPS     = game:GetService("MarketplaceService")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local cache, waiting = {}, {}
local function apply(label, p)
	local orig = label:GetAttribute("LivePriceOrig")
	if orig == nil then
		orig = label.Text
		label:SetAttribute("LivePriceOrig", orig)
	end
	local new = (string.gsub(orig, "%d+", tostring(p), 1))
	if label.Text ~= new then label.Text = new end
end
local function fetch(key, id, kind)
	if cache[key] or waiting[key] == true then return end
	waiting[key] = true
	task.spawn(function()
		local delay = 5
		for _ = 1, 8 do
			local ok, info = pcall(function()
				return MPS:GetProductInfo(id, kind == "GamePass" and Enum.InfoType.GamePass or Enum.InfoType.Product)
			end)
			local p = ok and info and tonumber(info.PriceInRobux)
			if p then
				cache[key] = p
				for label in pairs(waiting[key .. "_labels"] or {}) do
					if label.Parent then apply(label, p) end
				end
				waiting[key .. "_labels"] = nil
				return
			end
			task.wait(delay)
			delay = math.min(delay * 2, 120)
		end
		waiting[key] = nil   -- abandon pour l'instant ; un nouveau bouton relancera la demande
	end)
end
local function register(d)
	if not d:IsA("TextLabel") then return end
	local id = tonumber(d:GetAttribute("LivePriceId"))
	local kind = d:GetAttribute("LivePriceType")
	if not id or id <= 0 or (kind ~= "GamePass" and kind ~= "Product") then return end
	local key = kind .. id
	if cache[key] then apply(d, cache[key]) return end
	local set = waiting[key .. "_labels"] or setmetatable({}, { __mode = "k" })
	waiting[key .. "_labels"] = set
	set[d] = true
	fetch(key, id, kind)
end

-- même service pour d'autres scripts : _G.LivePrice(id, "GamePass" | "Product") → prix ou nil
_G.LivePrice = function(id, kind)
	id = tonumber(id)
	if not id then return nil end
	local key = (kind == "GamePass" and "GamePass" or "Product") .. id
	if not cache[key] then fetch(key, id, kind) end
	return cache[key]
end

for _, d in ipairs(playerGui:GetDescendants()) do register(d) end
playerGui.DescendantAdded:Connect(register)
