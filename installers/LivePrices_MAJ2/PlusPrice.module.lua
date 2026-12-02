--════════════════════════════════════════════════════════════════════════════
-- 💎 PLUS PRICE — le prix que Roblox va VRAIMENT débiter à CE joueur   [LivePrices v2]
--    📍 ModuleScript dans ReplicatedStorage (créé par l'installeur LivePrices_MAJ2)
--
--  Même technique que la fenêtre d'abonnement (qui affiche bien 1280 au lieu de 1599) :
--  on demande à Roblox, depuis le client, GetProductInfoAsync → PriceInRobux.
--  En plus, si Roblox détaille la réduction (UserBasePriceInRobux / PriceDiscountDetails),
--  on prend le plus bas des deux. AUCUN pourcentage inventé : uniquement ce que Roblox renvoie.
--
--  Utilisé par : LivePrices (tous les boutons), SubscriptionPopup, offers on screen,
--  GiftingClient, HalloweenEvent_Client, ChristmasEvent_Client.
--  Affichage SEULEMENT : le montant débité est toujours celui de la fenêtre d'achat Roblox.
--════════════════════════════════════════════════════════════════════════════
local M = {}
local said = {}

-- info = réponse de MarketplaceService:GetProductInfoAsync → prix à afficher (nombre) ou nil
function M.fromInfo(info, id, kind)
	if type(info) ~= "table" then return nil end
	local p = tonumber(info.PriceInRobux)
	if not p then return nil end
	local base = tonumber(info.UserBasePriceInRobux)
	local det = info.PriceDiscountDetails
	local off = 0
	if type(det) == "table" then
		for _, d in ipairs(det) do off += tonumber(type(d) == "table" and d.AmountInRobux) or 0 end
	end
	if base and off > 0 and base - off > 0 and base - off < p then p = base - off end
	local k = tostring(kind or "") .. tostring(id)
	if not said[k] then
		said[k] = true
		print(string.format("💎 [PlusPrice] %s %s : Roblox dit %s R$ (base %s, réduction %s) → affiché %d R$",
			tostring(kind or "Product"), tostring(id), tostring(info.PriceInRobux), tostring(info.UserBasePriceInRobux),
			off > 0 and (off .. " R$") or "aucune", p))
	end
	return p
end

return M
