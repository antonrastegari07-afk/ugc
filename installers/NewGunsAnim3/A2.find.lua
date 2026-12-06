	local p = (type(w) == "table") and w._port or nil
	if type(p) ~= "table" then
		for i = 1, 6 do tool:SetAttribute(PORTK[i], nil) end
		return
	end
