	place(plr.UserId, key)
	remote:FireAllClients(snapshot())
end)

-- un joueur qui arrive (ou rouvre le vote) demande l'état actuel
remote.OnServerEvent:Connect(function(plr, what)
	if what == "sync" then remote:FireClient(plr, snapshot()) end
end)
