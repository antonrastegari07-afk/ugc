		local res = workspace:Raycast(pos, step, params)
		local alSkips = 0   -- [AntiLag184] pièce invisible / non solide → ignorée, on relance le même pas
		while res and alSkips < 8 and alPassThrough(res.Instance) do
			alSkips += 1
			alIgnore[#alIgnore + 1] = res.Instance
			params.FilterDescendantsInstances = alIgnore
			res = workspace:Raycast(pos, step, params)
		end
		if res and elapsed >= (opts.armTime or 0.04) then
