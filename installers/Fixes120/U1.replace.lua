local function sanitize(e)
	return {
		id = e.id, u = tonumber(e.u), a = tonumber(e.a),
		n  = tostring(e.n or ("Player_" .. tostring(e.u))),
		an = tostring(e.an or ("UGC " .. tostring(e.a))),
		t  = tonumber(e.t),   -- [Fixes120] heure du redeem (ms)
	}
end

-- [Fixes120] 🕒 ORDRE TOUJOURS CORRECT : le plus récent en haut, le plus ancien en bas.
--   Avant, un redeem venu d'un autre serveur (ou pas encore sauvegardé) se mettait en haut, puis la
--   relecture le renvoyait plus bas → les UGC changeaient de place. Chaque redeem a maintenant son
--   heure, et la liste est TRIÉE par heure. Les anciens redeems (sans heure) gardent leur ordre.
local function sortFeed(list)
	for i, e in ipairs(list) do e._i = i end
	table.sort(list, function(a, b)
		local ta, tb = tonumber(a.t) or 0, tonumber(b.t) or 0
		if ta ~= tb then return ta > tb end
		return a._i < b._i
	end)
	for _, e in ipairs(list) do e._i = nil end
end
