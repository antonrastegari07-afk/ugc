		-- [TimedPass v2] « connu » = gamepass vérifié ET cadeaux (PermBoosts) chargés
		local c = permOwned[uid]
		local giftsKnown = true
		if _G.PermBoosts and _G.PermBoosts.isLoaded then
			local okL, l = pcall(_G.PermBoosts.isLoaded, uid)
			giftsKnown = okL and l == true
		end
		out.known = out.known or {}
		out.known[k] = c ~= nil and c[mult] ~= nil and giftsKnown
		out.perm[k] = out.known[k] and ownsPerm(uid, mult) or false
