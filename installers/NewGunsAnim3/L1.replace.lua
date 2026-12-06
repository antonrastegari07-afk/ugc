for _, b in ipairs(BOARD_LIST) do
	cachedBoards[b.id] = {}
	lastSaved[b.id]    = {}
end
-- 🔫 [NewGunsAnim v3] « ce joueur est-il dans le TOP affiché du classement des KILLS ? »
-- Lu par « tp1v1 new gestion » au début de chaque 1v1 : dans le top → Mk47 Mutant ; sorti du top → plus d'arme.
-- Même liste que celle affichée (top 100, reconstruite toutes les 2 min), décidée côté SERVEUR uniquement.
_G.IsInKillTop = function(userId)
	for _, e in ipairs(cachedBoards["Kills"] or {}) do
		if e.userId == userId then return true end
	end
	return false
end
