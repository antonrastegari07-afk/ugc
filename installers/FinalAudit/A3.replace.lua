for _, item in ipairs(GIFT_CONFIG.ITEMS) do
	local id = tonumber(item.productId) or 0
	-- 🛡️ [Audit v1] les produits de l'abonnement NORMAL (TimedPasses) ne peuvent PAS servir de cadeau :
	--    TimedPasses traite leur reçu en premier → c'est l'ACHETEUR qui recevrait les 30 jours, pas l'ami.
	if item.kind == "subscription" and (id == 3738659058 or id == 3738659296) then
		warn("⚠️ [GIFT_CONFIG] cadeau abonnement : " .. id .. " est le produit de l'abonnement normal — crée 2 NOUVEAUX produits « Gift Subscription » (section cachée en attendant)")
		id = 0
		item.productId = 0
	end

