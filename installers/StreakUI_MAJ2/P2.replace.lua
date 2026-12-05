		if exp > now then set[name] = true end
	end
	for name in pairs(permActive(rec, "gun")) do set[name] = true end   -- [StreakUI v2] armes permanentes
	return set
