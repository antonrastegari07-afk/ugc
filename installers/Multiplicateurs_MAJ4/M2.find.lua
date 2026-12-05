	economy.ProfileExtras = function(body, profile, hc)
		local uid = tonumber(profile and profile.userId)
		if not uid or not body or not body.Parent then return end
		local strip = headerStrip(hc)