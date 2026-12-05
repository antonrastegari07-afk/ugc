	if get("SettingPerfPreset") ~= m then setValue("SettingPerfPreset", m) end
	-- [SettingsPlus v1] « Noob's Friend » retiré → style Classic
	if get("SettingPointStyle") == 2 then setValue("SettingPointStyle", 0) end
	-- [SettingsPlus v1] ancien réglage Night → ciel « Night » dans la nouvelle liste (une seule fois)
	if player:GetAttribute("SettingNight") == true then
		if get("SettingSky") == "day" then setValue("SettingSky", "night") end
		setValue("SettingNight", false)
	end
