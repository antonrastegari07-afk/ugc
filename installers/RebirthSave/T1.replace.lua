_G.authorizeRebirth = function(userId)
	rebirthAuthorized[userId] = os.time()
	-- 🔄 [RebirthSave v1] Le rebirth est appliqué TOUT DE SUITE, ici, sur le serveur.
	--    Avant : le serveur attendait un 2e message du client (YesRebirthEvent). Si le joueur
	--    quittait entre les deux, le rebirth du jour était dépensé mais jamais appliqué
	--    → au retour il était sur son ancien checkpoint.
	--    Maintenant : retour au Checkpoint 1 + écriture de la sauvegarde dans la même seconde.
	local p = Players:GetPlayerByUserId(userId)
	if p and p.Parent and not dataLoading[userId] then
		rebirthAuthorized[userId] = nil   -- usage unique : le YesRebirthEvent qui suit est ignoré
		local ok, err = pcall(applyRebirthLogic, p)
		if not ok then warn("[RebirthSave] " .. tostring(err)) end
	end
end
