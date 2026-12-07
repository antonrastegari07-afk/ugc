	tool.Unequipped:Connect(OnUnequipped)
	-- [Fixes137] l'arme est prête (ses scripts écoutent « Equipped ») : PvPRespawnHelper peut la mettre
	--   en main tout de suite au respawn. Attribut LOCAL (jamais envoyé au serveur).
	tool:SetAttribute("WCReady", true)
