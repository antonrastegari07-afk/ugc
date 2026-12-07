	-- [Fixes128] « v2 » : les dispositions sauvegardées avant (v1, autre repère d'écran) sont ignorées
	if type(s) ~= "string" or s:sub(1, 3) ~= "v2;" then return out end