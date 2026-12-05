	if not r or saving[uid] then return false end
	saving[uid] = true
	r.lastSaveAt = os.time()   -- [BanReplay v7] évite une 2e sauvegarde automatique juste après
