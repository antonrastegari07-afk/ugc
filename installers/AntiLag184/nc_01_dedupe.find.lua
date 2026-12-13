zoneNotifEvent.OnClientEvent:Connect(function(player, isJoined)
	if not (player and player.UserId) then return end
