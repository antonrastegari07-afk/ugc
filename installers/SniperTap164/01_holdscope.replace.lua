		if not IsMobile or not A or not A.Scope then return false end
		-- [SniperTap164] option joueur : bouton Aim = on/off comme les autres armes, on tire avec le bouton de tir
		if GetSetting("SettingSniperTap", false) == true then return false end
		if A.HoldFire ~= nil then return A.HoldFire == true end