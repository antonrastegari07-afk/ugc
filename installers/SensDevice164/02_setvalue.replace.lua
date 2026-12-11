		setValue("SettingAimSensitivity", math.clamp(math.floor(hip * rel / 100 + 0.5), 1, 100))
		-- [SensDevice164] la sensi touchée est aussi rangée dans la case de CET appareil
		--   (seulement une fois la sauvegarde chargée : sinon on écraserait la vraie valeur)
		if loaded and player:GetAttribute(C.LoadedAttribute) == true then
			local dev = (UserInputService.TouchEnabled and not UserInputService.MouseEnabled) and "Mobile"
				or (GuiService:IsTenFootInterface() and "Console" or "PC")
			setValue("SettingHip" .. dev, math.clamp(math.floor(hip + 0.5), 1, 100))
			setValue("SettingRel" .. dev, math.clamp(math.floor(rel + 0.5), 25, 200))
		end
	end
