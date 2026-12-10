_G.ForceEnterArena = function(player)
	local uid = player.UserId
	if playerStates[uid] then return false end
