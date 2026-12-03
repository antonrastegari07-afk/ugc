		if #frames < 2 then watching = false ; toast("Replay vide", false) ; return end
		--  🌍 [BanReplay v3] StreamingEnabled : ton client ne charge que la map autour
		--  de TON perso. On demande d'abord la zone où commence le replay.
		for _, f in ipairs(frames) do
			if type(f.p) == "table" and f.p[3] then
				toast("⏳ Chargement de la zone…", true)
				pcall(function() player:RequestStreamAroundAsync(Vector3.new(f.p[1], f.p[2], f.p[3]), 6) end)
				break
			end
		end
		if not watching then return end
