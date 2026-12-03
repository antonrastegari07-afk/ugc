	dailyRewardClickCooldown[player.UserId] = now_click
	-- 🛡️ [Audit v1] déjà réclamé aujourd'hui (mémoire) → refus sans requête DataStore
	do
		local c = playerDataCache[player.UserId]
		if c and type(c.data) == "table" and c.data.claimedToday and c.data.lastClaimDate == getCurrentDateForPlayer(player) then
			claimDailyRewardEvent:FireClient(player, false, nil)
			return
		end
	end
	-- 🛡️ [Audit v1] un seul claim à la fois : si le DataStore est lent (> 3 s), un 2e clic relisait
	--    l'ancienne donnée (« pas encore réclamé ») → récompense donnée 2 fois. Verrou de 20 s max.
	_G.__dailyClaimBusy = _G.__dailyClaimBusy or {}
	local busyAt = _G.__dailyClaimBusy[player.UserId]
	if busyAt and os.clock() - busyAt < 20 then return end
	_G.__dailyClaimBusy[player.UserId] = os.clock()
	task.delay(20, function()
		if _G.__dailyClaimBusy[player.UserId] and os.clock() - _G.__dailyClaimBusy[player.UserId] >= 19 then
			_G.__dailyClaimBusy[player.UserId] = nil
		end
	end)

