			local keep = SCOPE.Keep[g.Name]
			if g.Name == "MobileFireGui" and Extra.holdScope and Extra.holdScope() then keep = false end   -- [Fixes147]
			if not g:IsA("ScreenGui") or keep or H.want[g] ~= nil or not g.Enabled then return end
