-- 🆔 [TimedPass v2] tes produits « Subsciption » (utilisés seulement si l'ID ci-dessus vaut encore 0)
local PRODUCT_IDS_V2 = { [5] = 3738659058, [10] = 3738659296 }
for mult, id in pairs(PRODUCT_IDS_V2) do
	local p = CONFIG.PRODUCTS[mult]
	if p and (tonumber(p.id) or 0) <= 0 then p.id = id end
end
local BY_PRODUCT = {}
