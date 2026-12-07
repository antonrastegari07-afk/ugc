	elseif phase == "vote" and lastVote and not voteGui.Enabled
		and type(lastVote.options) == "table" and #lastVote.options > 0 then   -- [Fixes124] jamais vide
		openVote(lastVote.options, lastVote.voters, lastVote.roundWinner)
