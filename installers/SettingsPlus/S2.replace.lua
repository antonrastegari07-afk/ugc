	elseif spec.kind == "range" then
		if type(value) ~= "number" or value ~= value then return nil end
		return math.clamp(math.floor(value + 0.5), spec.min, spec.max)
	elseif spec.kind == "text" then   -- [SettingsPlus v1] texte court, sans caractère de contrôle
		if type(value) ~= "string" or #value == 0 or #value > (spec.max or 60) or value:find("%c") then return nil end
		return value
	end
