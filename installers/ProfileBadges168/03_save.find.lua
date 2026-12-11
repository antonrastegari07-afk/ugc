	local uid = player.UserId
	if boostWritten[uid] == m then return end
	boostWritten[uid] = m
	task.spawn(function()
		local ok = pcall(function()
			boostStore:SetAsync(tostring(uid), { m = m, t = os.time() })
		end)