	elseif action == "search" then
		-- 🔎 [BanReplay v2] TOUS les replays d'un joueur (ID ou pseudo exact), même ceux sortis
		--    de la liste des 150 derniers : lecture des clés « r_<id>_… » du DataStore.
		if not rl(player.UserId, "s", 2) then return { ok = false, msg = "trop rapide, attends 2 s" } end
		local uid = tonumber(a)
		if not uid and type(a) == "string" and #a >= 3 and #a <= 20 and a:match("^[%w_]+$") then
			local okN, id = pcall(function() return Players:GetUserIdFromNameAsync(a) end)
			uid = okN and id or nil
		end
		uid = uid and math.floor(uid) or nil
		if not uid or uid <= 0 then return { ok = false, msg = "joueur introuvable (tape son ID ou son pseudo exact)" } end
		local okName, name = pcall(function() return Players:GetNameFromUserIdAsync(uid) end)
		local out = {}
		local okL = pcall(function()
			local pages = STORE:ListKeysAsync("r_" .. uid .. "_", 50)
			for _ = 1, 4 do   -- 200 replays max pour un même joueur
				for _, k in ipairs(pages:GetCurrentPage()) do
					local at = tonumber(string.match(k.KeyName, "^r_%d+_(%d+)$"))
					if at then table.insert(out, { k = k.KeyName, u = uid, at = at }) end
				end
				if pages.IsFinished then break end
				pages:AdvanceToNextPageAsync()
			end
		end)
		if not okL and #out == 0 then return { ok = false, msg = "recherche impossible pour l'instant, réessaie" } end
		return { ok = true, uid = uid, name = okName and name or tostring(uid), list = out }
	elseif action == "get" then
