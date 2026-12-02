-- 🆔 [TimedPass v3] tes produits « Subsciption » : IMPOSÉS ici (x5 = 3738659058, x10 = 3738659296),
--    même si d'autres ID ont été tapés plus haut (ex. le même ID copié pour les deux)
local PRODUCT_IDS_V2 = { [5] = 3738659058, [10] = 3738659296 }
for mult, id in pairs(PRODUCT_IDS_V2) do
	local p = CONFIG.PRODUCTS[mult]
	if p then
		if (tonumber(p.id) or 0) > 0 and p.id ~= id then
			warn(string.format("⏳ [TimedPass] x%d : ID %s remplacé par %d", mult, tostring(p.id), id))
		end
		p.id = id
	end
end
-- 🔎 au démarrage du serveur : nom + prix de chaque produit dans la console (pour vérifier d'un coup d'œil)
task.spawn(function()
	for _, mult in ipairs({ 5, 10 }) do
		local id = CONFIG.PRODUCTS[mult] and CONFIG.PRODUCTS[mult].id
		local ok, pi = pcall(function() return MPS:GetProductInfo(id, Enum.InfoType.Product) end)
		if ok and pi then
			print(string.format("⏳ [TimedPass] abonnement x%d → produit %d « %s » à %s R$", mult, id, tostring(pi.Name), tostring(pi.PriceInRobux)))
		else
			warn(string.format("⏳ [TimedPass] abonnement x%d → produit %s introuvable chez Roblox", mult, tostring(id)))
		end
	end
end)
