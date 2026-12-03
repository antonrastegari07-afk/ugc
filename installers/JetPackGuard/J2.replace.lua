boostSoundEvent.OnServerEvent:Connect(function(player, soundName)
	if not jetOk(player, "snd", 12, 6) then return end -- [JetGuard v1]

