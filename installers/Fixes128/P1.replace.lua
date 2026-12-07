		-- [Fixes128] 🗳️ BUG DU VOTE VIDE BLOQUÉ : en arrivant en arène PENDANT le compte à rebours (join,
		--   changement de serveur), le panneau de vote était OUVERT (vide) au lieu d'être fermé, et rien
		--   ne le refermait. Maintenant on ne le rouvre QUE s'il était déjà ouvert (animation de fermeture).
		local wasOpen = voteGui.Enabled
		if wasOpen then
			TweenService:Create(menuScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = computeFactor() * 0.9}):Play()
			task.delay(0.18, function() if phase == "countdown" then voteGui.Enabled = false end end)
		end
		if inArena and wasOpen then openVote(data.options or {}, data.voters, "keep") end   -- (se ferme : pas de saut de largeur)
