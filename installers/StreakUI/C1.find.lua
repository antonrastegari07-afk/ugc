			if ref and ref.claimable and not ref.pending and srClaim then
				ref.pending   = true   -- verrou local immédiat
				ref.claimable = false
				refreshTrack()         -- retire le pulse tout de suite
				srClaim:FireServer(day)
			end
