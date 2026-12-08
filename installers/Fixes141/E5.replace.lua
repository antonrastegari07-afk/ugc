	char.ChildAdded:Connect(function(c)
		if c:IsA("Tool") then
			held = c.Name
			-- [Fixes141] dernière arme tenue en PvP (arme à feu ou faux), retenue pour le prochain TP
			if player:GetAttribute("InArena") == true and (isWeapon(c) or c:GetAttribute("JackScythe") ~= nil)
				and lastWeapon ~= c.Name then
				lastWeapon = c.Name
				pcall(function() TeleportService:SetTeleportSetting("PvPLastWeapon", c.Name) end)
			end
		end
	end)
