local stuckSince = nil   -- [Fixes128] filet de sécurité du panneau de vote
RunService.Heartbeat:Connect(function()
	local now = workspace:GetServerTimeNow()
	if phase == "countdown" then
		local remain = endsAt - now
		-- [Fixes128] 🗳️ FILET : panneau de vote encore ouvert plus d'1 s pendant le compte à rebours
		--   (quelle que soit la raison) → il est fermé. Plus jamais d'écran figé.
		if voteGui.Enabled then
			stuckSince = stuckSince or os.clock()
			if os.clock() - stuckSince > 1 then voteGui.Enabled = false; stuckSince = nil end
		else
			stuckSince = nil
		end
