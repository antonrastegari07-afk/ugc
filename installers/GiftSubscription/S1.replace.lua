	----------------------------------------------------- ABONNEMENT  [GiftSub v1]
	--  +30 jours de x5 / x10 au receveur, via TimedPasses (même écriture atomique que l'achat,
	--  PurchaseId mémorisé → jamais livré deux fois). Pas prêt → false (rien n'a bougé, re-file).
	if kind == "subscription" then
		if type(_G.TimedPassGift) ~= "function" then return false end
		local ok, why = _G.TimedPassGift(player, item.mult, gift.pid)
		if ok then return true, nil end
		if why == "already" then   -- il a eu le pass PERMANENT entre-temps → compensation comme les autres doublons
			local comp = compensationFor(item, gift.rbx)
			if creditPoints(player, comp, "GiftDuplicate") then
				return true, "compensated:" .. comp
			end
		end
		return false
	end

	warn("⚠️ [Gift] type inconnu : " .. tostring(kind))
