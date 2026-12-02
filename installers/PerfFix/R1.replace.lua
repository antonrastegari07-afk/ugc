	-- ⚡ [PerfFix v1] plus de tri géant ici (pic CPU serveur) ; pause d'une image toutes les 5000 fiches
	local list, n = {}, 0
	for _, e in pairs(byUid) do
		n += 1
		list[n] = e
		if n % 5000 == 0 then task.wait() end
	end
	pageCache.list, pageCache.at = list, os.clock()
