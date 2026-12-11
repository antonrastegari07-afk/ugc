	local uid = player.UserId
	-- [ProfileBadges168] + Roblox Plus vu la dernière fois qu'il a joué (p = 1 / 0), même écriture
	local pr = (player.MembershipType == Enum.MembershipType.Premium) and 1 or 0
	local key = tostring(m) .. ":" .. pr
	if boostWritten[uid] == key then return end
	boostWritten[uid] = key
	task.spawn(function()
		local ok = pcall(function()
			boostStore:SetAsync(tostring(uid), { m = m, t = os.time(), p = pr })
		end)