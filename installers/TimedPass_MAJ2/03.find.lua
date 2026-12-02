		local c = {}
		for mult, passId in pairs(CONFIG.PERM_PASS) do
			local ok, own = pcall(function() return MPS:UserOwnsGamePassAsync(uid, passId) end)
			c[mult] = ok and own == true
		end
		permOwned[uid] = c
