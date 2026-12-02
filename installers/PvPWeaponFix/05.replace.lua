			-- 🛡️ [PvPDupFix v1] Les armes sont déjà dans le StarterGear → Roblox les recopie
			--    lui-même dans le sac. On ne les redonne QUE si elles n'y sont vraiment pas
			--    (sinon la copie arrivait après et on avait tout en double).
			if not hasGuns then
				local sgR = player:FindFirstChild("StarterGear")
				local inGear = false
				if sgR then
					for _, t in ipairs(sgR:GetChildren()) do
						if t:IsA("Tool") and t:GetAttribute("ArenaWeapon") == true then inGear = true break end
					end
				end
				if inGear then
					-- filet : toujours rien dans 2 s → on les donne
					task.delay(2, function()
						if not (player.Parent and player.Character == char and playerStates[uid] and _G.PlayersInArena[uid]) then return end
						for _, holder in ipairs({ player:FindFirstChildOfClass("Backpack"), char }) do
							if holder then
								for _, t in ipairs(holder:GetChildren()) do
									if t:IsA("Tool") and t:GetAttribute("ArenaWeapon") == true then return end
								end
							end
						end
						giveGuns(player)
					end)
				else
					giveGuns(player)
				end
			end
