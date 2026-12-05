			if ref and ref.claimable and not ref.pending and srClaim then
				ref.pending   = true   -- verrou local immédiat
				ref.claimable = false
				-- [StreakUI v1] refreshTrack est déclaré plus bas : l'appeler ici plantait le clic
				-- (le claim d'un jour n'était JAMAIS envoyé au serveur et le jour restait bloqué)
				if nodeRefs.refresh then nodeRefs.refresh() end
				srClaim:FireServer(day)
				task.delay(6, function()   -- pas de réponse du serveur → on débloque le jour et on redemande l'état
					local r = nodeRefs[day]
					if r and r.pending then
						r.pending = nil
						if nodeRefs.refresh then nodeRefs.refresh() end
						if srRequest then pcall(function() srRequest:FireServer() end) end
					end
				end)
			end
