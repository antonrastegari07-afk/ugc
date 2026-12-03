	elseif action == "rig" then
		-- clone de l'avatar pour le lecteur : placé dans TON PlayerGui = visible par toi seul
		if not rl(player.UserId, "rig", 3) then return { ok = false, msg = "trop rapide" } end
		local uid = tonumber(a)
		if not uid then return { ok = false } end
		local okM, model = pcall(function() return Players:CreateHumanoidModelFromUserId(uid) end)
		if not okM or not model then return { ok = false, msg = "avatar indisponible" } end
		rigCount[player.UserId] = (rigCount[player.UserId] or 0) + 1
		model.Name = "ReplayRig_" .. rigCount[player.UserId]
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BaseScript") then d:Destroy() end
		end
		model.Parent = player:WaitForChild("PlayerGui")
		task.delay(30, function() if model.Parent and model.Parent:IsA("PlayerGui") then model:Destroy() end end)
		return { ok = true, name = model.Name }
