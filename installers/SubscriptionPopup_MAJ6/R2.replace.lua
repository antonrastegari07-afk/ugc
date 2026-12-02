			out.boost, out.boostAt = v.m, tonumber(v.t)
		end
		pending -= 1
	end)
	pending += 1   -- ⏳ [SubPopup v6] abonnement en cours (même cache de 60 s, lecture seule)
	task.spawn(function()
		local ok, v = pcall(function() return subStore:GetAsync("tp_" .. uid) end)
		if ok and type(v) == "table" and type(v.e) == "table" then
			out.s5, out.s10 = tonumber(v.e["5"]), tonumber(v.e["10"])
		end
		pending -= 1
	end)
