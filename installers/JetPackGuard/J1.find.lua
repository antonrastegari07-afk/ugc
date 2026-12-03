sonicEvent.OnServerEvent:Connect(function(player, playerCFrame)
	if not playerCFrame or typeof(playerCFrame) ~= "CFrame" then
		warn("CFrame invalide reçu de", player.Name)
		return
	end

	sonicClientEvent:FireAllClients(playerCFrame)

