	elseif action == "rig" then
		-- clone de l'avatar pour le lecteur : placé dans TON PlayerGui = visible par toi seul
		--  [BanReplay v3] fiabilisé : 1) description de l'avatar du joueur + corps du
		--  MÊME type que dans le replay (R6/R15, sinon ses animations ne jouent pas),
		--  2) l'avatar tel quel, 3) en dernier recours un perso blocky par défaut.
		--  Chaque étape a 2 essais (les services avatar de Roblox ratent parfois).
		if not rl(player.UserId, "rig", 3) then return { ok = false, msg = "trop rapide" } end
		local uid = tonumber(type(a) == "table" and a[1] or a)
		if not uid then return { ok = false } end
		local rigType
		local want = type(a) == "table" and a[2]
		if want == "R6" or want == "R15" then
			rigType = Enum.HumanoidRigType[want]
		else
			local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			rigType = h and h.RigType or Enum.HumanoidRigType.R6
		end
		local function try(fn)
			for i = 1, 2 do
				local ok, res = pcall(fn)
				if ok and res then return res end
				if i == 1 then task.wait(1) end
			end
		end
		local blocky = false
		local model = try(function()
			local desc = Players:GetHumanoidDescriptionFromUserId(uid)
			return desc and Players:CreateHumanoidModelFromDescription(desc, rigType)
		end) or try(function() return Players:CreateHumanoidModelFromUserId(uid) end)
		if not model then
			blocky = true
			model = try(function()
				return Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), rigType)
			end)
		end
		if not model then return { ok = false, msg = "avatar indisponible" } end
		rigCount[player.UserId] = (rigCount[player.UserId] or 0) + 1
		model.Name = "ReplayRig_" .. rigCount[player.UserId]
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BaseScript") then d:Destroy() end
		end
		--  un avatar non-Archivable ne se copie pas (:Clone() = nil côté admin)
		model.Archivable = true
		for _, d in ipairs(model:GetDescendants()) do pcall(function() d.Archivable = true end) end
		model.Parent = player:WaitForChild("PlayerGui")
		task.delay(300, function() if model.Parent and model.Parent:IsA("PlayerGui") then model:Destroy() end end)
		return { ok = true, name = model.Name, blocky = blocky }
