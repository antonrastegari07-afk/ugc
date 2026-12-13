	place(plr.UserId, key)
	-- [AntiLag184] ⚡ les votes de 0,25 s sont envoyés ENSEMBLE (avant : 1 envoi à tous par clic, jusqu'à
	--   ~8 clics/s par joueur × 15 joueurs). Les photos apparaissent au même endroit, ¼ s plus tard au pire.
	if not alFlushQueued then
		alFlushQueued = true
		task.delay(0.25, function()
			alFlushQueued = false
			remote:FireAllClients(snapshot())
		end)
	end
end)

-- un joueur qui arrive (ou rouvre le vote) demande l'état actuel
local alLastSync = setmetatable({}, { __mode = "k" })   -- [AntiLag184] 2 demandes / s max par joueur
remote.OnServerEvent:Connect(function(plr, what)
	if what ~= "sync" then return end
	local now = os.clock()
	if alLastSync[plr] and now - alLastSync[plr] < 0.5 then return end
	alLastSync[plr] = now
	remote:FireClient(plr, snapshot())
end)
