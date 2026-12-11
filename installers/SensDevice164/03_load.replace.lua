	local wasOpen = panelOpen
	panelOpen = false
	-- [SensDevice164] sensi de CET appareil : déjà réglée ici → on la remet ; 1re fois ici → on copie
	--   la sensi actuelle (celle du dernier appareil). Rien si la sauvegarde n'a pas été reçue.
	if player:GetAttribute(C.LoadedAttribute) == true then
		local dev = (UserInputService.TouchEnabled and not UserInputService.MouseEnabled) and "Mobile"
				or (GuiService:IsTenFootInterface() and "Console" or "PC")
		local sh = tonumber(player:GetAttribute("SettingHip" .. dev)) or 0
		local sr = tonumber(player:GetAttribute("SettingRel" .. dev)) or 0
		if sh >= 1 then
			if get("SettingHipSensitivity") ~= sh then setValue("SettingHipSensitivity", sh) end
			if sr >= 25 and get("SettingAimSensRel") ~= sr then setValue("SettingAimSensRel", sr) end
		end
		-- (re)remplit la case de l'appareil : copie la 1re fois, et répare une case à moitié vide
		local hip = math.clamp(math.floor((tonumber(get("SettingHipSensitivity")) or 50) + 0.5), 1, 100)
		local rel = math.clamp(math.floor((tonumber(get("SettingAimSensRel")) or 100) + 0.5), 25, 200)
		if sh ~= hip then setValue("SettingHip" .. dev, hip) end
		if sr ~= rel then setValue("SettingRel" .. dev, rel) end
	end
