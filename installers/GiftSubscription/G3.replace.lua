	elseif item.kind == "subscription" then   -- [GiftSub v1]
		return "x" .. item.mult .. " Points — 30 days"
	elseif item.kind == "vip" then
		return "VIP"
