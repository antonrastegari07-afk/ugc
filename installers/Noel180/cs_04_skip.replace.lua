	-- [Noel180] 📦 le Skip atteint le marteau : numéro réservé AVANT de faire payer (épuisé → pas de demande de Robux)
	local i0 = nextTier(st.d) or (#TIERS + 1)
	for k = i0, math.min(#TIERS, i0 + count - 1) do
		if isHammerTier(TIERS[k]) then
			local okH, msg = reserveHammer(player)
			if not okH then
				push(player, "toast", { Kind = "error", Text = msg })
				pushView(player, true)
				return
			end
		end
	end
	if freeBuy(uid, prod.ProductId) then
		-- 🧪 testeur : pas de vrais Robux, mais EXACTEMENT le chemin du vrai reçu (sauvegarde puis récompenses)
		if not applyProduct(player, { kind = "skip", count = prod.Count }, testPid(), true) then
