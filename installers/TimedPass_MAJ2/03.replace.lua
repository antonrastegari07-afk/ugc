		local c = {}
		permOwned[uid] = c
		for mult, passId in pairs(CONFIG.PERM_PASS) do
			-- [TimedPass v2] échec Roblox = « inconnu » (abonnement de ce niveau à 0) et on réessaie
			local attempt = 0
			while p.Parent and permOwned[uid] == c do
				local ok, own = pcall(function() return MPS:UserOwnsGamePassAsync(uid, passId) end)
				if ok then c[mult] = (own == true) break end
				attempt += 1
				task.wait(math.min(60, 5 * attempt))
			end
		end
		if permOwned[uid] ~= c then return end
