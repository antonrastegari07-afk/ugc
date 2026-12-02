			if player.Parent and player.Character == character and not _G.PlayersInArena[userId] then
				if reloadCF then
					teleportAfterReload(player, character, reloadCF)
				else
					local checkpoint = checkpointMap[loadedName]
					if checkpoint then
						moveCharacter(character, checkpoint)
					end
				end
			end
