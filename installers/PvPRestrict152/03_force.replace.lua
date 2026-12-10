_G.ForceEnterArena = function(player)
	local uid = player.UserId
	if playerStates[uid] then return false end
	-- [PvPRestrict152] arrivé par le navigateur de serveurs alors qu'il est restreint → pas d'arène :
	--   on retire le marquage « en arène » posé à l'arrivée et on le refait apparaître → son checkpoint
	if _G.PvPRestrict and _G.PvPRestrict.Blocked(player, 6) then
		_G.PlayersInArena[uid] = nil
		player:SetAttribute("InArena", false)
		task.defer(function() if player.Parent then player:LoadCharacter() end end)
		return false
	end
