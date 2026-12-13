			local start, rawEnds = data[1], data[2]
			if typeof(start) ~= "Vector3" or type(rawEnds) ~= "table" then return end
			-- style : le client ne l'envoie que quand il change → le serveur le garde
			local st = tracerStyleOf[player]
			if type(data[3]) == "table" then
				st = { s = alStyle(data[3]), v = ((st and st.v) or 0) + 1 }   -- [AntiLag184] style nettoyé
				tracerStyleOf[player] = st
			end
			-- [AntiLag184] 12 points d'arrivée max, que des positions, à portée de l'arme ; départ près du tireur
			if not alNearShooter(char, start, 80) then return end
			local ends = {}
			for i = 1, 12 do
				local e = rawEnds[i]
				if typeof(e) ~= "Vector3" then break end
				local d = (e - start).Magnitude
				if not (d <= cfg.Range + 500) then break end
				ends[i] = e
			end
			if #ends == 0 then return end
