		task.wait(0.6)
		nodeRefs.claimingAll = false
		-- [StreakUI v1] jours restés sans réponse du serveur → débloqués (sinon plus de bouton CLAIM)
		task.wait(5)
		local stuck = false
		for _, d in ipairs(days) do
			if nodeRefs[d] and nodeRefs[d].pending then nodeRefs[d].pending = nil; stuck = true end
		end
		if stuck then
			refreshTrack()
			if srRequest then pcall(function() srRequest:FireServer() end) end
		end
