	{ id = "exploit", label = "🚫 Exploit", color = C.RED, metrics = {
		{ id = "exploit_infractions", label = "Infractions" },
	} },
	-- [PvPRestrict158] ⚔️ restrictions PvP (tap sur un joueur → sa fiche, avec l'historique)
	{ id = "pvp", label = "⚔️ PvP", color = C.ORANGE, metrics = {
		{ id = "pvp_restrictions", label = "Restrictions" },
		{ id = "pvp_last",         label = "Last", isDate = true },
		{ id = "pvp_bans",         label = "Bans", isDate = true },
	} },
}