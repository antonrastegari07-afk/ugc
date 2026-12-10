	if not ok then
		warn("[ServerBrowser] Téléport échoué:", err)
		joinFailedEvent:FireClient(player, "failed")
	end
end)

TeleportService.TeleportInitFailed:Connect(function(player, result, message)
	warn("[ServerBrowser] TeleportInitFailed:", result, message)
	if player and player.Parent then
		-- [ServerPanel152] raison lisible pour le bouton du joueur (texte fixe, rien d'autre n'est envoyé)
		local reason = "failed"
		if result == Enum.TeleportResult.GameFull then reason = "full"
		elseif result == Enum.TeleportResult.GameEnded then reason = "closed"
		elseif result == Enum.TeleportResult.Flooded or result == Enum.TeleportResult.IsTeleporting then reason = "wait" end
		joinFailedEvent:FireClient(player, reason)
	end
end)
