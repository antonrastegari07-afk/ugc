	granting[uid] = true
	local rec = allocate(player)
	granting[uid] = nil
	if not rec then return false end
	owners[uid] = { serial = rec.serial, gold = rec.gold == true }
