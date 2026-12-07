			table.insert(old, 1, item)
			sortFeed(old)   -- [Fixes120] sauvegarde aussi dans le bon ordre
			while #old > MAX_FEED do table.remove(old) end
