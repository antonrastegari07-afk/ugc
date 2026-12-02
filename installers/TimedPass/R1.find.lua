	-- 🎄 [ChristmasEvent] Pass de Noël
	if type(_G.ChristmasEventReceipt) == "function" then
		local decision = _G.ChristmasEventReceipt(receiptInfo)
		if decision ~= nil then return decision end
	end
