--════════════════════════════════════════════════════════════════════════════
-- 💎 PLUS PRICE — le VRAI prix d'un pass / produit pour CE joueur   [LivePrices v2]
--    📍 ModuleScript dans ReplicatedStorage (créé par l'installeur LivePrices_MAJ2)
--
--  Utilisé par : LivePrices (tous les boutons d'achat), SubscriptionPopup, offers on screen,
--  GiftingClient, HalloweenEvent_Client, ChristmasEvent_Client.
--
--  1) Roblox envoie lui-même la réduction (UserBasePriceInRobux / PriceDiscountDetails)
--     → on affiche SON prix, exact au Robux près.
--  2) Roblox ne l'envoie pas (c'est le cas en Studio : le serveur ET ton client recevaient
--     1280 pour l'abonnement x5, donc aucune réduction n'était appliquée nulle part)
--     ET le joueur a Roblox Plus → on calcule nous-mêmes :
--        -10 % les 2 premiers mois, -20 % à partir du 3e (règle officielle Roblox Plus).
--     Roblox ne donne la date de début de l'abonnement Plus QUE s'il a été pris dans CE jeu.
--     Sans cette date → -10 %, le minimum garanti : le prix affiché n'est JAMAIS plus bas
--     que ce que Roblox va vraiment débiter.
--  3) Pas de Roblox Plus → prix normal.
--
--  Affichage SEULEMENT : le montant débité est toujours celui de la fenêtre d'achat Roblox.
--════════════════════════════════════════════════════════════════════════════
local Players = game:GetService("Players")
local MPS     = game:GetService("MarketplaceService")

local M = {}
local player = Players.LocalPlayer
local subInfo        -- nil = pas encore demandé · "wait" = en cours · table / false = réponse
local said = {}

local function hasPlus()
	if not player then return false end
	local ok, v = pcall(function() return player.HasRobloxSubscription end)
	if ok and v == true then return true end
	-- ancien nom (Premium) : même abonnement, gardé au cas où la propriété ci-dessus n'existe pas encore
	local ok2, prem = pcall(function() return player.MembershipType == Enum.MembershipType.Premium end)
	return ok2 and prem == true
end
M.hasPlus = hasPlus

-- pourcentage de réduction Roblox Plus du joueur : 0, 10 ou 20
function M.plusPercent()
	if not hasPlus() then return 0 end
	if subInfo == nil then
		subInfo = "wait"
		local ok, d = pcall(function() return MPS:GetRobloxSubscriptionDetailsAsync(player) end)
		subInfo = (ok and type(d) == "table") and d or false
	end
	local t0 = os.clock()
	while subInfo == "wait" and os.clock() - t0 < 10 do task.wait(0.1) end
	local st = type(subInfo) == "table" and subInfo.StartTime or nil
	if typeof(st) == "DateTime" then
		local a, b = st:ToUniversalTime(), DateTime.now():ToUniversalTime()
		local months = (b.Year - a.Year) * 12 + (b.Month - a.Month) - ((b.Day < a.Day) and 1 or 0)
		return months >= 2 and 20 or 10
	end
	return 10
end

-- info = réponse de MarketplaceService:GetProductInfoAsync → prix à afficher (nombre) ou nil
function M.fromInfo(info, id, kind)
	if type(info) ~= "table" then return nil end
	local p = tonumber(info.PriceInRobux)
	if not p then return nil end
	local shown, how = p, nil
	local base = tonumber(info.UserBasePriceInRobux)
	local det = info.PriceDiscountDetails
	if (base and p < base) or (type(det) == "table" and #det > 0) then
		how = "réduction envoyée par Roblox (exact)"
	else
		local pct = M.plusPercent()
		if pct > 0 and p > 0 and p <= 1000000 then
			shown = p - math.floor(p * pct / 100)
			how = "Roblox Plus -" .. pct .. " % (calculé)"
		else
			how = hasPlus() and "Roblox Plus, aucune réduction" or "pas de Roblox Plus"
		end
	end
	local k = tostring(kind or "") .. tostring(id or info.ProductId or info.AssetId or "?")
	if not said[k] then
		said[k] = true
		print(string.format("💎 [PlusPrice] %s %s : %s R$ → affiché %d R$ (%s)", tostring(kind or "Product"),
			tostring(id or info.ProductId or info.AssetId or "?"), tostring(info.PriceInRobux), shown, how))
	end
	return shown
end

return M
