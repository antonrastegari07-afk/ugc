	return math.clamp(tonumber(player:GetAttribute(AMOUNT_KEY)) or 60, 10, 200) / 100   -- [SettingsPlus v4] 60 % par défaut
