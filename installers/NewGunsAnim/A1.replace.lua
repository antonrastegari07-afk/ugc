		-- [NewGunsAnim v1] arme générée : rien de publié pour elle → on garde le repère
		-- d'œil calculé à la fabrication (attribut texte SightDefault = "X,Y,Z,RX,RY,RZ,Back")
		local def = tool:GetAttribute("SightDefault")
		if type(def) == "string" and def ~= "" then
			local i = 0
			for v in string.gmatch(def, "[^,]+") do
				i += 1
				if i <= 7 then tool:SetAttribute(SIGK[i], tonumber(v) or ((i == 7) and 0.25 or 0)) end
			end
			tool:SetAttribute("SightOn", true)
			return
		end
		tool:SetAttribute("SightOn", nil)
		for i = 1, 7 do tool:SetAttribute(SIGK[i], nil) end
