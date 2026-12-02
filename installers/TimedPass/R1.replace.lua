	-- 🎄 [ChristmasEvent] Pass de Noël
	if type(_G.ChristmasEventReceipt) == "function" then
		local decision = _G.ChristmasEventReceipt(receiptInfo)
		if decision ~= nil then return decision end
	end
	-- ⏳ [TimedPass v1] Pass x5 / x10 pour 30 jours (renvoie nil si ce n'est pas un de ses produits)
	if type(_G.TimedPassReceipt) == "function" then
		local okTP, decision = pcall(_G.TimedPassReceipt, receiptInfo)
		if not okTP then return Enum.ProductPurchaseDecision.NotProcessedYet end   -- erreur = Roblox réessaiera
		if decision ~= nil then return decision end
	end
