chatNotifEvent.OnClientEvent:Connect(function(message)
	task.spawn(displayChatMessage, message) -- chaque annonce indépendante (une attente ne bloque pas les autres)
end)
