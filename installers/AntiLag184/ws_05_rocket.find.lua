			if not budgetOk(player.UserId, "rkt", 4) then return end
			if data[1] and data[2] and data[3] then
				WeaponFX:FireAllClients("Rocket", player, data[1], data[2], data[3])
			end
