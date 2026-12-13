			-- [AntiLag184] ⚡ LAG PVP : ces 6 attributs partaient chez TOUS les joueurs à CHAQUE balle. Ils ne
			--   servent qu'au serveur, à la mort. On n'envoie plus que ce qui change (distance arrondie au stud,
			--   heure rafraîchie au plus toutes les 0,25 s). Écran de mort / killfeed : mêmes infos.
			alSetAttr(hum, "CombatLastHitBy", attacker.UserId)
			alSetAttr(hum, "CombatLastWeapon", weaponName)
			alSetAttr(hum, "CombatLastTool", tool.Name)
			alSetAttr(hum, "CombatLastHead", isHead)
			alSetAttr(hum, "CombatLastDist", (aRoot and tRoot) and math.floor((aRoot.Position - tRoot.Position).Magnitude + 0.5) or 0)
			local alAt = hum:GetAttribute("CombatLastAt")
			if type(alAt) ~= "number" or os.clock() - alAt >= 0.25 then hum:SetAttribute("CombatLastAt", os.clock()) end
