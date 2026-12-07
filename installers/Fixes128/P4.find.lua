	elseif phase == "vote" and lastVote and not voteGui.Enabled then
		openVote(lastVote.options or {}, lastVote.voters, lastVote.roundWinner)
