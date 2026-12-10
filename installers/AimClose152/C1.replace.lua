		PreserveDirectHits = true, -- une cible déjà sous le rayon n'est pas redirigée
		-- [AimClose152] 📱 MOBILE SEULEMENT : aide un PEU plus forte de PRÈS. De loin = exactement comme avant.
		--   De près, le corps est énorme à l'écran : le petit cercle en pixels (mesuré depuis le CENTRE
		--   des pièces) ne l'attrapait presque plus → aide inutile. Maintenant, de près, on mesure depuis
		--   le BORD de la pièce, et la force / le rayon montent progressivement jusqu'à +CloseBoost.
		CloseBoost = 0.25, -- +25 % maximum de près ; 0 = coupe complètement ce bonus
		CloseNear  = 8,    -- STUDS : bonus complet à cette distance ou moins
		CloseFar   = 25,   -- STUDS : aucun bonus au-delà (de loin = inchangé)
