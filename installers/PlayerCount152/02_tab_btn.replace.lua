			{ id = "ugc", label = "🎽 Joueurs & UGC" }, { id = "buy", label = "💸 Achats & pubs" },
			{ id = "online", label = "👥 En ligne" },   -- [PlayerCount152]
		}, ST.tab, BLUE, function(id) ST.tab = id ; screenStats(false) end)
		if ST.tab == "online" then renderOnline(body, 10)   -- [PlayerCount152]
		elseif ST.tab == "ugc" then renderUGC(body, 10) else renderBuy(body, 10) end