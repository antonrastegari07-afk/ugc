-- 💎 [LivePrices v1] prix EXACT que Roblox fait payer à CE joueur (réduction Premium réelle,
--    prix régional…), demandé à Roblox. Tant que la réponse n'est pas arrivée (ou si Roblox
--    ne répond pas) → le prix de base de la liste, jamais une réduction devinée.
local livePrice = {}
local function displayPrice(basePrice, offer)
	local id = offer and (offer.passId or offer.productId)
	if id and livePrice[id] then return tostring(livePrice[id]) end
	if not basePrice then return "" end
	return tostring(basePrice)
end
task.spawn(function()
	local MPS = game:GetService("MarketplaceService")
	for _, o in ipairs(OFFERS) do
		local id = o.passId or o.productId
		if id and not livePrice[id] then
			for attempt = 1, 3 do
				local ok, info = pcall(function()
					return MPS:GetProductInfo(id, o.passId and Enum.InfoType.GamePass or Enum.InfoType.Product)
				end)
				local p = ok and info and tonumber(info.PriceInRobux)
				if p then livePrice[id] = p break end
				task.wait(5 * attempt)
			end
			task.wait(0.2)
		end
	end
end)
