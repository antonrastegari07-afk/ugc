	-- 🛡️ [Audit v1] lecture DataStore : 1 fois toutes les 10 s par joueur max (sinon un tricheur
	--    vidait le quota de lectures du serveur, ce qui retardait le chargement des POINTS)
	_G.__tutoFJ = _G.__tutoFJ or {}
	local last = _G.__tutoFJ[userId]
	if last and os.clock() - last.at < 10 then return last.v end
	-- Fallback : lire le DataStore directement
	local ok, data = pcall(function()
