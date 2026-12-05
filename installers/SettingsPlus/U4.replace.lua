	if d and d.type == "dropdown" then   -- [SettingsPlus v1] nom lisible dans « Unsaved changes »
		local nm = XS.nameOf(d, (v == nil) and d.default or v)
		if nm then return nm end
	end
	if d and d.type == "choice" then
