-- [VerifiedJoins168] ☑️ SUIVI DES JOUEURS VÉRIFIÉS (badge Roblox) QUI REJOIGNENT LE JEU
--   Arrivée d'un joueur vérifié → ajouté (ou remonté en tête, avec son nombre de visites) dans une
--   liste COMMUNE à tous les serveurs : DataStore « VerifiedJoins_v1 », clé « list », 200 derniers.
--   Écritures groupées (au plus 1 toutes les 10 s par serveur) ; rien pour les joueurs non vérifiés.
--   Lecture : RemoteFunction « AdminGetVerifiedJoins », réservée aux admins (isAdmin), 1 appel / 1,5 s.
do
	local VJ = { KEY = "list", MAX = 200, pending = {}, flushing = false,
		cache = nil, cacheAt = 0, last = {}, seen = {} }
	VJ.store = DataStoreService:GetDataStore("VerifiedJoins_v1")
	local vjFn = ReplicatedStorage:FindFirstChild("AdminGetVerifiedJoins") or Instance.new("RemoteFunction")
	vjFn.Name = "AdminGetVerifiedJoins"
	vjFn.Parent = ReplicatedStorage

	-- fusion : chaque entrée du lot passe en tête (ancienne ligne du même joueur retirée, visites +1)
	function VJ.merge(list, batch)
		for _, e in ipairs(batch) do
			local c = 0
			for i = #list, 1, -1 do
				local x = list[i]
				if type(x) ~= "table" then
					table.remove(list, i)
				elseif x.u == e.u then
					c = math.max(c, tonumber(x.c) or 1)
					table.remove(list, i)
				end
			end
			table.insert(list, 1, { u = e.u, n = e.n, d = e.d, t = e.t, p = e.p, c = c + 1 })
		end
		while #list > VJ.MAX do table.remove(list) end
		return list
	end

	function VJ.flush()
		if VJ.flushing or #VJ.pending == 0 then return end
		VJ.flushing = true
		task.delay(10, function()
			local batch = VJ.pending
			VJ.pending = {}
			local ok, res = pcall(function()
				return VJ.store:UpdateAsync(VJ.KEY, function(old)
					return VJ.merge((type(old) == "table") and old or {}, batch)
				end)
			end)
			if ok then
				VJ.cache, VJ.cacheAt = (type(res) == "table") and res or VJ.cache, os.clock()
			else
				warn("[VerifiedJoins168] écriture ratée : " .. tostring(res))
				for _, e in ipairs(batch) do
					e.try = (e.try or 0) + 1
					if e.try <= 3 then table.insert(VJ.pending, e) end
				end
			end
			VJ.flushing = false
			if #VJ.pending > 0 then VJ.flush() end
		end)
	end

	function VJ.onJoin(p)
		local okV, ver = pcall(function() return p.HasVerifiedBadge end)
		if not okV or ver ~= true then return end
		local now = os.time()
		if VJ.seen[p.UserId] and now - VJ.seen[p.UserId] < 600 then return end   -- rejoin rapide : 1 seule ligne
		VJ.seen[p.UserId] = now
		table.insert(VJ.pending, { u = p.UserId, n = p.Name, d = p.DisplayName, t = now,
			p = (p.MembershipType == Enum.MembershipType.Premium) and 1 or 0 })
		VJ.flush()
	end
	Players.PlayerAdded:Connect(VJ.onJoin)
	for _, p in ipairs(Players:GetPlayers()) do task.spawn(VJ.onJoin, p) end
	Players.PlayerRemoving:Connect(function(p) VJ.last[p.UserId] = nil end)
	-- fermeture du serveur : on laisse le dernier lot s'écrire (20 s max)
	game:BindToClose(function()
		local t0 = os.clock()
		while (VJ.flushing or #VJ.pending > 0) and os.clock() - t0 < 20 do task.wait(0.5) end
	end)

	vjFn.OnServerInvoke = function(plr)
		if not isAdmin(plr.UserId) then return { ok = false, msg = "Réservé aux admins." } end
		local now = os.clock()
		if VJ.last[plr.UserId] and now - VJ.last[plr.UserId] < 1.5 then
			return { ok = false, msg = "Attends une seconde…" }
		end
		VJ.last[plr.UserId] = now
		if not VJ.cache or now - VJ.cacheAt > 20 then
			local ok, v = pcall(function() return VJ.store:GetAsync(VJ.KEY) end)
			if ok then
				VJ.cache, VJ.cacheAt = (type(v) == "table") and v or {}, now
			elseif not VJ.cache then
				return { ok = false, msg = "Lecture impossible pour l'instant, réessaie." }
			end
		end
		local list = VJ.merge(table.clone(VJ.cache), VJ.pending)   -- + arrivées pas encore écrites
		local here = {}
		for _, p in ipairs(Players:GetPlayers()) do table.insert(here, p.UserId) end
		return { ok = true, list = list, here = here, max = VJ.MAX }
	end
end

-- 🔒 Cleanup rate limits
Players.PlayerRemoving:Connect(function(p)