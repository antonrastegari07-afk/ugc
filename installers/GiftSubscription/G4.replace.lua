	if item.kind == "spins"      then return "Added to the daily wheel" end
	if item.kind == "subscription" then return "1 month of x" .. item.mult .. " points · adds 30 days" end   -- [GiftSub v1]
