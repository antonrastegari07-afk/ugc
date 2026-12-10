	st.lastCountedT = now
	st.lastStrikeT  = now

	-- [PvPRestrict152] détection retenue EN ARÈNE → transmise au système de restriction PvP
	--   (lui ne garde que les détections ≥ 80 % et demande 3 détections en 10 min).
	--   Jamais en mode TEST (shadow) : rien n'est puni.
	if not shadow and _G.PvPRestrict and _G.PlayersInArena and _G.PlayersInArena[player.UserId] then
		pcall(_G.PvPRestrict.Report, player, vType, conf)
	end
