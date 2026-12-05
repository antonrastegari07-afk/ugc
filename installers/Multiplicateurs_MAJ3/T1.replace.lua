local lastActive = {}  -- [uid] = { [mult] = date de fin déjà envoyée au registre }   [MultiReg v3]
-- 🔁 [MultiReg v3] le registre des multiplicateurs reçoit la DATE DE FIN de chaque abonnement
--    (actif ou terminé) : il sait tout seul quand un abonnement finit, même joueur hors ligne.
--    Une seule note par abonnement et par session (ou quand la date change : achat / cadeau).
local function noteRegistry(uid)
	local MR = _G.MultiplierRegistry
	if not (MR and MR.NoteSub) or not loaded[uid] then return end
	local d = data[uid]
	lastActive[uid] = lastActive[uid] or {}
	for mult in pairs(CONFIG.PRODUCTS) do
		local exp = d and d.e and tonumber(d.e[tostring(mult)])
		if exp and lastActive[uid][mult] ~= exp then
			lastActive[uid][mult] = exp
			local p = Players:GetPlayerByUserId(uid)
			pcall(MR.NoteSub, uid, "x" .. mult, exp, p and p.Name, p and p.DisplayName)
		end
	end
end
local function announce(uid, force)
	local total = subMult(uid)
	noteRegistry(uid)
	if not force and (lastMult[uid] or 0) == total then lastMult[uid] = total return end
	lastMult[uid] = total
	local ev = changedEvent()
	if ev then
		local perm = 0
		if _G.PermBoosts and _G.PermBoosts.getMultiplier then perm = _G.PermBoosts.getMultiplier(uid) or 0 end
		ev:Fire(uid, perm)   -- les scripts de points / anti-triche / profil se recalent
	end
	local p = Players:GetPlayerByUserId(uid)
	if p then
		local d = data[uid]
		for mult in pairs(CONFIG.PRODUCTS) do
			local exp = d and d.e and tonumber(d.e[tostring(mult)])
			p:SetAttribute("TimedPassX" .. mult, (exp and exp > os.time()) and exp or nil)
		end
	end
end
