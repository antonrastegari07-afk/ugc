	if playerStates[uid] then
		print("⚠️ " .. player.Name .. " est déjà en arène")
		return
	end
	-- [PvPRestrict152] joueur restreint / banni du PvP → refusé (le message lui est envoyé)
	if _G.PvPRestrict and _G.PvPRestrict.Blocked(player) then return end