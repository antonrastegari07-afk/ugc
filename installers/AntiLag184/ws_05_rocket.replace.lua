			if not budgetOk(player.UserId, "rkt", 4) then return end
			-- [AntiLag184] 🛡️ la roquette relayée à tous : vrais types, valeurs bornées, départ près du tireur
			local startCF, dir, rk = data[1], data[2], alRocket(data[3])
			if typeof(startCF) ~= "CFrame" or typeof(dir) ~= "Vector3" or not rk then return end
			local dm = dir.Magnitude
			if not (dm > 0.1 and dm < 10) then return end
			dir = dir.Unit
			if not alNearShooter(char, startCF.Position, 60) then return end
			table.insert(alShots, { t = os.clock(), p = startCF.Position, d = dir, n = 0,
				r = math.clamp(rk.ERadius or 30, 10, 100) + 60 })
			if #alShots > 8 then table.remove(alShots, 1) end
			WeaponFX:FireAllClients("Rocket", player, startCF, dir, rk)
