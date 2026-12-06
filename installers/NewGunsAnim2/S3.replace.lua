		elseif action == "ReloadStart" then   -- [NewGunsAnim v2]
			if not ammo then return end
			if not budgetOk(player.UserId, "rld", 4) then return end
			ammoSettle()
			ammo.reloadAt = os.clock()

		elseif action == "Flash" then
			if not budgetOk(player.UserId, "fx", maxHitsPerSec + 10) then return end
			if data[1] and ammo then   -- [NewGunsAnim v2] 1 tir = 1 balle
				ammoSettle()
				if ammo.clip <= 0 then return end   -- plus de balles côté serveur : tir ni montré ni compté
				ammo.clip -= 1
				local nowA = os.clock()
				if nowA - ammo.lastShotAt > 1.5 then ammo.credit = 0 end
				ammo.credit = math.min(ammo.credit + 1, 3)
				ammo.lastShotAt = nowA
			end
