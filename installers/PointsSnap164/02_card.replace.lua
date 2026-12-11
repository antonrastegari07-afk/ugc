	-- [PointsSnap164] 📸 POINTS HISTORY : une photo par jour de connexion (≥ 200 000 points), gardée 1 mois
	do
		local ps = profile.pointsSnap
		local list = type(ps) == "table" and type(ps.list) == "table" and ps.list or {}
		local dropped = false
		for i = 1, #list - 1 do
			if (tonumber(list[i].p) or 0) < (tonumber(list[i + 1].p) or 0) then dropped = true break end
		end
		local _, sRows = statCard(body, 12, "📸 POINTS HISTORY (1 / day, 1 month)", dropped and C.ORANGE or Color3.fromRGB(120, 200, 255))
		if type(ps) ~= "table" then
			statRow(sRows, 1, "Status", "unavailable (PointsSnap164 not running)", C.TEXT_DIM)
		elseif ps.error then
			statRow(sRows, 1, "Status", "DataStore read failed, try again", C.ORANGE)
		elseif #list == 0 then
			statRow(sRows, 1, "No snapshot", "only players ≥ " .. fmtNum(ps.min or 200000) .. " pts", C.TEXT_DIM)
		else
			for i, e in ipairs(list) do
				if i > 31 then break end
				local p = tonumber(e.p) or 0
				local nextOlder = list[i + 1] and tonumber(list[i + 1].p)
				local delta = ""
				local col = C.TEXT_WHITE
				if nextOlder then
					local d = p - nextOlder
					if d < 0 then delta = "  (" .. fmtNum(d) .. ")"; col = C.RED
					elseif d > 0 then delta = "  (+" .. fmtNum(d) .. ")"; col = C.GREEN end
				end
				local reb = (tonumber(e.r) or 0) > 0 and ("  · R" .. tostring(e.r)) or ""
				statRow(sRows, i, os.date("!%d/%m/%Y", tonumber(e.t) or 0), fmtNum(p) .. reb .. delta, col)
			end
		end
	end

	-- LIVE (online)
	if profile.isOnline then
