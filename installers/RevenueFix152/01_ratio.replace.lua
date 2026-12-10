local giftNotes, recentIds = {}, {}

-- [RevenueFix152] 💱 PRIX RÉELLEMENT PAYÉ
--   Les produits (dev products) étaient déjà comptés au montant VRAIMENT dépensé (CurrencySpent du reçu
--   Roblox : prix régional du pays / réduction comprise). Mais les GAMEPASS n'ont pas de reçu : ils étaient
--   comptés au PLEIN prix du catalogue → revenus trop hauts pour les joueurs qui paient moins cher.
--   Maintenant : un gamepass est compté avec le rapport « payé / prix catalogue » vu sur les reçus du MÊME
--   joueur (son pays), sinon la moyenne des derniers reçus du serveur, sinon le prix catalogue (comme avant).
--   Ces montants restent marqués « estimés » (e = 1), comme avant. Rien n'est réécrit dans l'historique.
local PriceRatio = { user = {}, ring = {}, pos = 0 }
function PriceRatio.note(uid, paid, catalog)
	paid, catalog = tonumber(paid), tonumber(catalog)
	if not (paid and catalog and catalog > 0 and paid > 0) then return end
	local r = math.clamp(paid / catalog, 0.05, 1)
	PriceRatio.user[uid] = r
	PriceRatio.pos = PriceRatio.pos % 200 + 1
	PriceRatio.ring[PriceRatio.pos] = r
end
function PriceRatio.estimate(uid, catalog)
	local r = PriceRatio.user[uid]
	if not r and #PriceRatio.ring >= 5 then
		local s = 0
		for _, v in ipairs(PriceRatio.ring) do s += v end
		r = s / #PriceRatio.ring
	end
	return math.max(0, math.floor((tonumber(catalog) or 0) * (r or 1) + 0.5))
end
Players.PlayerRemoving:Connect(function(p) PriceRatio.user[p.UserId] = nil end)
