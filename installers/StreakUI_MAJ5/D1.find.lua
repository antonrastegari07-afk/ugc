	updateClaimButton = function()   -- (local du script : refreshTrack voit la nouvelle version)
		if not okBtn then return end
		claimMode = #claimableList > 0
		paintOk()
	end
