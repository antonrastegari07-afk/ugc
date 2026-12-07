		if voteGui.Enabled then
			TweenService:Create(menuScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = computeFactor() * 0.9}):Play()
			task.delay(0.18, function() if phase == "countdown" then voteGui.Enabled = false end end)
		end
		if inArena then openVote(data.options or {}, data.voters, "keep") end   -- (se ferme : pas de saut de largeur)
