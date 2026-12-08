		-- [Fixes148] DÉSACTIVÉ : en 3e personne libre on ne peut PAS viser (comme avant la v145).
		--   Viser = 1re personne ou visée épaule (lock). Le retour au zoom d'avant reste actif par sécurité.
		if want and not F and Extra.freeScopeAllowed == true then
