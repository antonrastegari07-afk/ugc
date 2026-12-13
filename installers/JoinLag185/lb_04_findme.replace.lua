	local function scrollToMe(b, again)
		local me = LocalPlayer and LocalPlayer.UserId
		-- [JoinLag185] ta ligne n'est peut-être pas encore construite (lignes construites en scrollant) :
		--   on la construit, puis on scrolle dessus deux images plus tard (le temps du UIListLayout)
		if not again and me and b.view.ensureUser and b.view:ensureUser(me) then
			task.spawn(function()
				RunService.Heartbeat:Wait() ; RunService.Heartbeat:Wait()
				if b.scroll.Parent then scrollToMe(b, true) end
			end)
			return true
		end
		for _, E in ipairs(b.view.entries) do
