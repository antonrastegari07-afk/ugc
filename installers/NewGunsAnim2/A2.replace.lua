	local p = (type(w) == "table") and w._port or nil
	if type(p) ~= "table" then
		-- [NewGunsAnim v2] arme générée : rien de publié → on garde la fenêtre d'éjection
		-- mesurée à la fabrication (attribut texte PortDefault = "X,Y,Z,RX,RY,RZ")
		local def = tool:GetAttribute("PortDefault")
		if type(def) == "string" and def ~= "" then
			local i = 0
			for v in string.gmatch(def, "[^,]+") do
				i += 1
				if i <= 6 then tool:SetAttribute(PORTK[i], tonumber(v) or 0) end
			end
			return
		end
		for i = 1, 6 do tool:SetAttribute(PORTK[i], nil) end
		return
	end
