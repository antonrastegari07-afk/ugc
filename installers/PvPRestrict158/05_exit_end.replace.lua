	print("✅ " .. player.Name .. " a quitté l'arène")
end
exitArenaEvent.OnServerEvent:Connect(pvpExitHandler)
-- [PvPRestrict158] sortie forcée par le serveur (restriction PvP) : même chemin qu'un clic sur « Exit »
_G.ForceExitArena = function(player)
	if not player or not player.Parent then return end
	debounce[player.UserId] = nil
	pvpExitHandler(player)
end