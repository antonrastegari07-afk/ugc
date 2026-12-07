	sortFeed(merged)   -- [Fixes120] toujours du plus récent au plus ancien
	while #merged > MAX_FEED do table.remove(merged) end
