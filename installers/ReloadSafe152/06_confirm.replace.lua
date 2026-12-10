		if typeof(target) == "CFrame" then
			-- [ReloadSafe152] endroit AFK pas sûr → on arrête ici : l'appelant renvoie sur le checkpoint
			if not teleportAfterReload(player, character, target) then return false end
		else