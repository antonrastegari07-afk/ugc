	task.spawn(function()
		local ok, profile = pcall(function() return getProfileEvent:InvokeServer(name) end)
		if not body.Parent then return end
		renderProfile(body, (ok and profile) or { error = "Failed to fetch profile" })
	end)
