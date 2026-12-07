		-- [Fixes124] jamais de panneau de vote SANS map à voter
		if inArena and type(data.options) == "table" and #data.options > 0 then
			openVote(data.options, data.voters, data.roundWinner)
		end
