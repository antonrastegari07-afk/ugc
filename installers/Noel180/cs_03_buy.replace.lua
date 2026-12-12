	if pointsIn(tier.Reward) > 0 and not pointsReady(player.UserId) then return refuse(player, "buy_points", "Try again in a moment.") end
	-- [Noel180] 📦 marteau : un numéro est réservé AVANT de retirer les coins (épuisé → refusé, rien n'est retiré)
	if isHammerTier(tier) then
		local okH, msg = reserveHammer(player)
		if not okH then
			push(player, "toast", { Kind = "error", Text = msg })
			pushView(player, true)
			return
		end
	end
	local ok = commit(player, function(d)
