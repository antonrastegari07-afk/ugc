			local start, ends = data[1], data[2]
			if typeof(start) ~= "Vector3" or type(ends) ~= "table" or #ends > 12 then return end
			-- style : le client ne l'envoie que quand il change → le serveur le garde
			local st = tracerStyleOf[player]
			if type(data[3]) == "table" then
				st = { s = data[3], v = ((st and st.v) or 0) + 1 }
				tracerStyleOf[player] = st
			end
