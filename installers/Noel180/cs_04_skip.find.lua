	if freeBuy(uid, prod.ProductId) then
		-- 🧪 testeur : pas de vrais Robux, mais EXACTEMENT le chemin du vrai reçu (sauvegarde puis récompenses)
		if not applyProduct(player, { kind = "skip", count = prod.Count }, testPid(), true) then
