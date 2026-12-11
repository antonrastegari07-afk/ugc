		for d in pairs(P.hid) do if d.Parent then pcall(function() d.LocalTransparencyModifier = 0 end) end end
		P.hid = setmetatable({}, { __mode = "k" })   -- [SettingsPerf167]