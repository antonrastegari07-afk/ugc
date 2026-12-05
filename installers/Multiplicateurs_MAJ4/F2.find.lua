	table.insert(ACTIONS, { id = "favorites", name = "⭐ FAVORIS", color = GOLD })
	if economy.HOME_TABS and economy.HOME_TABS[1] and type(economy.HOME_TABS[1].ids) == "table" then
		table.insert(economy.HOME_TABS[1].ids, "favorites")   -- onglet 👥 Joueurs
	end