	if not ok then return Enum.ProductPurchaseDecision.NotProcessedYet end
	if snapshot then data[uid] = { e = snapshot.e, cb = tonumber(snapshot.cb) or 0, h = snapshot.h } end -- [SubPopup v6]
