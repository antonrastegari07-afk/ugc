	task.spawn(function()
		local ok, profile = pcall(function() return getProfileEvent:InvokeServer(name) end)
		-- [MultiReg v3] 2 profils ouverts à moins de 2 s d'écart (ex. depuis une liste) : on réessaie au lieu d'une erreur
		if ok and type(profile) == "table" and type(profile.error) == "string" and profile.error:find("Rate limited", 1, true) then
			task.wait(2.1)
			if not body.Parent then return end
			ok, profile = pcall(function() return getProfileEvent:InvokeServer(name) end)
		end
		if not body.Parent then return end
		renderProfile(body, (ok and profile) or { error = "Failed to fetch profile" })
	end)
