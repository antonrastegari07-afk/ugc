	for id, d in pairs(DEFAULT) do out[id] = copy(d) end
	for k, v in pairs(LOOK_DEF) do skin[k] = v end   -- [Fixes136] look par défaut, puis celui sauvegardé
