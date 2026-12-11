	-- [ProfileBadges168] ☑️ badge vérifié Roblox (public, même cache de 60 s)
	local okU, infos = pcall(function()
		return game:GetService("UserService"):GetUserInfosByUserIdsAsync({ uid })
	end)
	if okU and type(infos) == "table" and type(infos[1]) == "table" then
		out.verified = (infos[1].HasVerifiedBadge == true) and 1 or 0
	end

	if not out.kills and out.boardKills then out.kills = out.boardKills end