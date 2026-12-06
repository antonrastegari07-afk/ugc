			local info = (type(data[6]) == "table") and data[6] or nil
			if ammo then   -- [NewGunsAnim v3] le dégât doit venir d'un vrai tir récent
				local nowA = os.clock()
				if info and info.v ~= nil then
					if info.v == ammo.lastV then
						ammo.vHits += 1
						if ammo.vHits > math.max(1, cfg.Pellets or 1) + 2 then return end
					elseif ammo.credit > 0 and nowA - ammo.lastShotAt <= 1.5 then
						ammo.credit -= 1
						ammo.lastV, ammo.vHits = info.v, 1
					else
						return
					end
				elseif nowA - ammo.lastShotAt > 1 then
					return
				end
			end
