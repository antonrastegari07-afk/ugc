	-- [NewGunsAnim v3] ♾️ les récompenses PERMANENTES déjà récupérées sont gardées À VIE :
	-- elles ne comptent pas pour le « nouveau cycle » et restent marquées comme récupérées.
	local function isPermDay(day)
		local r = Config.Rewards[day]
		return r ~= nil and r.type == "perm"
	end
	local mx = 0
	for day in pairs(rec.claimedSet) do if day > mx and not isPermDay(day) then mx = day end end
	if mx > 0 and rec.streak < mx then
		local kept = {}
		for day in pairs(rec.claimedSet) do if isPermDay(day) then kept[day] = true end end
		rec.claimedSet = kept
