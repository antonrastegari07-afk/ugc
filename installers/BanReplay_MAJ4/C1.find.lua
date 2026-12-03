		for _, f in ipairs(frames) do
			if type(f.p) == "table" and f.p[3] then
				toast("⏳ Chargement de la zone…", true)
				pcall(function() player:RequestStreamAroundAsync(Vector3.new(f.p[1], f.p[2], f.p[3]), 6) end)
				break
			end
		end
		if not watching then return end
