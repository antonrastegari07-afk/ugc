	if pointsIn(tier.Reward) > 0 and not pointsReady(player.UserId) then return refuse(player, "buy_points", "Try again in a moment.") end
	local ok = commit(player, function(d)
