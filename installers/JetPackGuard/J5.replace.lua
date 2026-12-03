flameEvent.OnServerEvent:Connect(function(player, enabled)
	if not jetOk(player, "flame", 12, 6) then return end -- [JetGuard v1]
	enabled = enabled == true

