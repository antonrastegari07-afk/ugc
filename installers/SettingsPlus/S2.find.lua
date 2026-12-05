	elseif spec.kind == "range" then
		if type(value) ~= "number" or value ~= value then return nil end
		return math.clamp(math.floor(value + 0.5), spec.min, spec.max)
	end