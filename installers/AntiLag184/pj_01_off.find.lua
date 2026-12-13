joinEvent.OnServerEvent:Connect(function(player)
	-- Envoie à tous les autres joueurs sauf celui qui a cliqué
	for _, otherPlayer in ipairs(Players:GetPlayers()) do
		if otherPlayer ~= player then
			zoneNotifEvent:FireClient(otherPlayer, player, true)
		end
	end
end)