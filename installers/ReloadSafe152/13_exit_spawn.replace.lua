			-- [ReloadSafe152] posé sur le vrai sol
			if _G.SafeTeleportToPart then _G.SafeTeleportToPart(char, originalSpawn)
			else _G.SafeTeleport(char, originalSpawn.CFrame * CFrame.new(0, 3, 0)) end