local function addLocal(item)
	if seen[item.id] then return false end
	seen[item.id] = true
	table.insert(feed, 1, item)
	while #feed > MAX_FEED do
		local r = table.remove(feed)
		seen[r.id] = nil
	end
	newEvt:FireAllClients(toClient(item))
	return true
end
