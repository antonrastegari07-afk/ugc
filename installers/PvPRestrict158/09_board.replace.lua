	elseif boardId == "exploit_infractions" then return { entries = readOrdered(EXPLOIT_RANK, n) or {} }
	-- [PvPRestrict158] ⚔️ classements PvP (écrits par PvPRestrict158 seulement quand une sanction tombe)
	elseif boardId == "pvp_restrictions" or boardId == "pvp_last" or boardId == "pvp_bans" then
		local name = (boardId == "pvp_restrictions" and "PvPRestrict_count")
			or (boardId == "pvp_last" and "PvPRestrict_last") or "PvPRestrict_ban"
		local key = "pvp158:" .. name
		if not gameBoardHandles[key] then
			local okS, st = pcall(function() return DataStoreService:GetOrderedDataStore(name) end)
			if not okS then return { entries = {} } end
			gameBoardHandles[key] = st
		end
		return { entries = readOrdered(gameBoardHandles[key], n) or {} }
	end
	return { entries = {} }