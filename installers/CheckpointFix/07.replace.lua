			if player.Parent and player.Character == character and not _G.PlayersInArena[userId] then
				-- 🛡️ [CPFix v1] TP VÉRIFIÉ : la position n'est confirmée que si le joueur y est vraiment.
				--    Position AFK ratée → on retombe sur son checkpoint (au lieu de rester au spawn).
				local done = false
				if reloadCF then
					done = CPFix.moveAndConfirm(player, character, reloadCF)
				end
				if not done then
					if not checkpointsLoaded then waitForCheckpointsLoaded(player, 20) end
					local checkpoint = CPFix.resolve(loadedName)
					if checkpoint then
						CPFix.moveAndConfirm(player, character, checkpoint)
					else
						warn(string.format("⚠️ [CPFix] %s : %s introuvable dans la map (progression protégée)",
							player.Name, tostring(loadedName)))
					end
				end
			end
