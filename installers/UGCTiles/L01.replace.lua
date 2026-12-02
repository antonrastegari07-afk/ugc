		-- 🎽 [UGCTiles v1] photo du joueur AU MOMENT du redeem (pour la fiche admin)
		local snapPt, snapRb, snapMu
		pcall(function()
			snapPt = _G.getCurrentPlaytime and tonumber(_G.getCurrentPlaytime(userId)) or nil
			local pl2 = Players:GetPlayerByUserId(userId)
			if pl2 then
				snapPt = snapPt or tonumber(pl2:GetAttribute("PlaytimeSeconds"))
				snapRb = tonumber(pl2:GetAttribute("RebirthCount"))
				snapMu = tonumber(pl2:GetAttribute("PointsMultiplier"))
			end
		end)
		local c, sp = updatePlayerRecord(userId, {
			a = entry.a, an = entry.an, ai = entry.ai, p = entry.p,
			f = entry.f, s = entry.s, t = entry.t, rbx = entry.rbx,
			pt = snapPt and math.floor(snapPt) or nil, rb = snapRb, pa = entry.pa,
			mu = snapMu and math.floor(snapMu * 100 + 0.5) / 100 or nil,
		}, countSpent)
