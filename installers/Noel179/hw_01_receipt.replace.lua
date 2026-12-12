	local uid = player.UserId
	-- un achat rejoué arrive souvent juste à la connexion : on attend que la sauvegarde soit chargée et posée
	local tw = os.clock()
	while player.Parent and not settledOk(uid) and os.clock() - tw < 90 do task.wait(0.5) end
	-- [Noel179] 🎄 le pass de Noël utilise les MÊMES produits : une fois Halloween fini, un achat de ces produits
	--   est pour Noël (sauf un reçu qu'Halloween a DÉJÀ appliqué, rejoué par Roblox : il reste à Halloween).
	if not active() and xmasProduct(info.ProductId) then
		local st = pd(uid)
		if st and st.d and type(st.d.rc) == "table" and table.find(st.d.rc, tostring(info.PurchaseId)) then return GRANTED end
		if type(_G.ChristmasEventReceipt) ~= "function" then return NOT_YET end   -- Noël pas encore prêt : Roblox rejouera
		return nil                                                                -- → bloc « Pass de Noël » juste après
	end
	if applyProduct(player, prod, tostring(info.PurchaseId), false) then return GRANTED end
	return NOT_YET
end
_G.HalloweenEventReceipt = processReceipt
