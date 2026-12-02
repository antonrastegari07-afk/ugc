	if pendingSaves[userId] then return false end
	-- 🛡️ [PtsSafe v1] le verrou est posé juste avant l'écriture (plus bas) : une erreur pendant
	--    la préparation ne peut plus bloquer TOUTES les sauvegardes du joueur jusqu'à son départ.
