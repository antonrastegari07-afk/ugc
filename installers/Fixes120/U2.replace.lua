local function addLocal(item)
	if seen[item.id] then return false end
	seen[item.id] = true
	table.insert(feed, 1, item)
	sortFeed(feed)   -- [Fixes120] à sa place selon son heure (pas forcément en haut)
	while #feed > MAX_FEED do
		local r = table.remove(feed)
		seen[r.id] = nil
	end
	if not seen[item.id] then return true end   -- trop ancien : pas affiché
	if feed[1] == item then
		newEvt:FireAllClients(toClient(item))            -- le plus récent : arrive en haut, en douceur
	else
		newEvt:FireAllClients({ full = clientList() })   -- plus ancien qu'un autre : liste complète, dans l'ordre
	end
	return true
end
