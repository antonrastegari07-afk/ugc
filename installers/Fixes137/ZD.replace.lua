		-- [Fixes137] arme mise en main par le serveur au respawn : elle est DÉJÀ sortie (pas d'animation)
		local spawnAt = tool:GetAttribute("SpawnEquipAt")
		if not (type(spawnAt) == "number" and math.abs(workspace:GetServerTimeNow() - spawnAt) < 3) then
			play("EquipFirst", 0.05, 1, true)
		end
