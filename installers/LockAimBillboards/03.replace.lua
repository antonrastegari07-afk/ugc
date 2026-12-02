	-- 🪧 [LockAimBB v1] BILLBOARDS AU-DESSUS DE LA TÊTE CACHÉS PENDANT LA VISÉE (chez toi seulement)
	--   "own" = seulement les tiens (ils sont juste devant la caméra épaule)
	--   "all" = ceux de tous les joueurs
	Extra.lockAimBBMode = "own"
	Extra.lockAimBillboards = function(on, quick)
		Extra.lockAimBBAt = os.clock()
		local hidden = Extra.lockAimBBHidden
		if not hidden then hidden = {} ; Extra.lockAimBBHidden = hidden end
		if not on then
			for g in pairs(hidden) do
				if g.Parent and g.Enabled == false then g.Enabled = true end
			end
			table.clear(hidden)
			return
		end
		local function consider(g)
			if not g.Enabled then return end   -- déjà caché (ou caché par un autre script)
			local target = g.Adornee or g.Parent
			if not target then return end
			local ok
			if Extra.lockAimBBMode == "all" then
				local m = target:IsA("Model") and target or target:FindFirstAncestorOfClass("Model")
				ok = m ~= nil and Players:GetPlayerFromCharacter(m) ~= nil
			else
				ok = MyCharacter ~= nil and (target == MyCharacter or target:IsDescendantOf(MyCharacter))
			end
			if ok then
				g.Enabled = false
				hidden[g] = true
			end
		end
		local function scan(root)
			if not root then return end
			for _, d in ipairs(root:GetDescendants()) do
				if d:IsA("BillboardGui") then consider(d) end
			end
		end
		scan(MyCharacter)
		if Extra.lockAimBBMode == "all" then
			for _, p in ipairs(Players:GetPlayers()) do
				if p.Character ~= MyCharacter then scan(p.Character) end
			end
		end
		-- billboards créés côté client (dans le PlayerGui, Adornee = ta tête) : seulement au début
		if not quick then
			scan(Players.LocalPlayer:FindFirstChildOfClass("PlayerGui"))
		end
	end
	Extra.lockAimReset = function()
		if Extra.lockAimBillboards then Extra.lockAimBillboards(false) end   -- 🪧 [LockAimBB v1]
