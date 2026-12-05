local lastActive = {}  -- [uid] = { [mult] = bool } (pour ne prévenir le registre qu'aux changements)
local function announce(uid, force)
	local total = subMult(uid)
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
	if _G.MultiplierRegistry and _G.MultiplierRegistry.Note then
		local d = data[uid]
		lastActive[uid] = lastActive[uid] or {}
		for mult in pairs(CONFIG.PRODUCTS) do
			local exp = d and d.e and tonumber(d.e[tostring(mult)])
			local on = exp ~= nil and exp > os.time()
			if lastActive[uid][mult] ~= on and (on or lastActive[uid][mult] ~= nil) then
				pcall(_G.MultiplierRegistry.Note, uid, "x" .. mult, "sb", on, "sub")
			end
			lastActive[uid][mult] = on
		end
	end
end
