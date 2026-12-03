		--  [BanReplay v4] c'est le SERVEUR qui charge la zone (2e point de chargement,
		--  comme l'écran de chargement du tuto). On attend que le sol soit là (5 s max).
		local focusEv = ReplicatedStorage:FindFirstChild("AdminBanReplayFocus")
		local startPos
		for _, f in ipairs(frames) do
			if type(f.p) == "table" and f.p[3] then startPos = Vector3.new(f.p[1], f.p[2], f.p[3]) ; break end
		end
		if startPos and focusEv then
			toast("⏳ Chargement de la zone…", true)
			focusEv:FireServer(startPos)
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			rp.FilterDescendantsInstances = { player.Character }
			local t0 = os.clock()
			while os.clock() - t0 < 5 do
				if workspace:Raycast(startPos + Vector3.new(0, 8, 0), Vector3.new(0, -120, 0), rp) then break end
				task.wait(0.2)
			end
		elseif not focusEv then
			toast("⚠️ Script serveur BanReplay pas à jour (map non chargée)", false)
		end
		if not watching then
			if focusEv then focusEv:FireServer(nil) end
			return
		end
