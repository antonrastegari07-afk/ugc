local rigCount = {}

adminFn.OnServerInvoke = function(player, action, a)
	if not player or not ADMIN[player.UserId] then return { ok = false, msg = "non admin" } end
