		local res = workspace:Raycast(pos, step, params)
		if res and elapsed >= (opts.armTime or 0.04) then
