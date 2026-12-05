_G.MultiplierRegistry = {
	-- pour les autres scripts serveur : enregistre un changement (ancien champ « sb » ignoré depuis la v3)
	Note = function(userId, passKey, field, value, src)
		if not BY_KEY[passKey] or (field ~= "gp" and field ~= "pb" and field ~= "vg") then return end
		task.spawn(commit, tonumber(userId), { [passKey] = { [field] = value }, src = src })
	end,
	-- 🔁 [MultiReg v3] abonnement 30 jours : date de FIN (appelé par TimedPasses à chaque achat / cadeau / connexion)
	NoteSub = function(userId, passKey, expiresAt, name, dname)
		if not BY_KEY[passKey] or not tonumber(expiresAt) then return end
		task.spawn(commit, tonumber(userId), { [passKey] = { x = tonumber(expiresAt) }, src = "sub", name = name, dname = dname })
	end,
}

--════════════════════════════════════════════════════════════
-- 🧹 [MultiReg v3] RÉPARATION UNIQUE des abonnements enregistrés par la v2
--   La v2 comptait un abonnement comme un pass permanent, sans date de fin.
--   On relit UNE fois la date de fin de ces joueurs-là (seulement eux) dans les
--   abonnements, sans jamais toucher aux abonnements eux-mêmes. Un seul serveur,
--   budget DataStore libre uniquement, 1 joueur par seconde.
--════════════════════════════════════════════════════════════
task.spawn(function()
	task.wait(200 + math.random(0, 60))
	if READ_ONLY then return end
	local okS, st = pcall(function() return REG:GetAsync("mig3") end)
	if not okS or (type(st) == "table" and st.done) then return end
	if not takeLease("lease_mig3", 1800) then return end
	local list = readAllEntries(true)
	if not list then return end
	local fixed = 0
	for i, e in ipairs(list) do
		if i % 500 == 0 then task.wait() end
		local m = tonumber(e.m) or 0
		local suspect = false
		for _, P in ipairs(PASSES) do
			if (P.key == "x5" or P.key == "x10") and bit32.band(m, P.bit) ~= 0
				and not (type(e.s) == "table" and e.s[P.key]) then
				suspect = true
			end
		end
		if suspect and tonumber(e.u) then
			if waitBudget(20, 120) then
				local okT, tp = pcall(function() return TP_STORE:GetAsync("tp_" .. e.u) end)
				if okT then
					local obs = { src = "sub", silent = true, x5 = {}, x10 = {} }
					if type(tp) == "table" and type(tp.e) == "table" then
						for k, x in pairs(tp.e) do
							local key = "x" .. tostring(k)
							if obs[key] and tonumber(x) then obs[key].x = tonumber(x) end
						end
					end
					commit(tonumber(e.u), obs)
					fixed += 1
				end
			end
			task.wait(1)
		end
	end
	pcall(function() REG:SetAsync("mig3", { done = true, n = fixed, at = now() }) end)
	if fixed > 0 then pcall(recount) end
	print("⚡ [MultiReg v3] Réparation des abonnements terminée (" .. fixed .. " joueur(s))")
end)
