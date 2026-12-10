	if not ok then
		warn("[ServerBrowser] Téléport échoué:", err)
		joinFailedEvent:FireClient(player)
	end
end)

TeleportService.TeleportInitFailed:Connect(function(player, result, message)
	warn("[ServerBrowser] TeleportInitFailed:", result, message)
	if player and player.Parent then
		joinFailedEvent:FireClient(player)
	end
end)
