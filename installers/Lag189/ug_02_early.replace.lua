	-- [Lag189] épuisé annoncé par le serveur pendant la construction étalée : on le réapplique juste après
	local early189 = ugcStockState[ugc.ButtonName] == false
	ugcStockState[ugc.ButtonName] = true
