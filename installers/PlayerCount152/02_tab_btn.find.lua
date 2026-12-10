			{ id = "ugc", label = "🎽 Joueurs & UGC" }, { id = "buy", label = "💸 Achats & pubs" },
		}, ST.tab, BLUE, function(id) ST.tab = id ; screenStats(false) end)
		if ST.tab == "ugc" then renderUGC(body, 10) else renderBuy(body, 10) end