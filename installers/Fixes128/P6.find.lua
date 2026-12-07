local function mountModel(src, token)
	if token ~= win.token or win.model then return end
	local ok, m = pcall(function() return src:Clone() end)
	if not ok or not m then return end
	local root = m:FindFirstChild("HumanoidRootPart")
	if root then m.PrimaryPart = root; root.Anchored = true end
	m:PivotTo(CFrame.new())   -- regarde vers la caméra (côté -Z)
	m.Parent = winWorld
	applyPose(m)
	startVictory(m)
	win.model = m
	win.t0 = os.clock()
	TweenService:Create(winPhoto, TweenInfo.new(0.25), { ImageTransparency = 1 }):Play()
	TweenService:Create(winVP, TweenInfo.new(0.3), { ImageTransparency = 0 }):Play()
	if win.conn then win.conn:Disconnect(); win.conn = nil end
	sceneLoop()
end

local function waitModel(info, token)
	local folder = ReplicatedStorage:FindFirstChild("CombatRoundWinner")
	local function check(m)
		if token ~= win.token then return true end
		if m and m.Name == "Winner" and m:GetAttribute("Round") == info.round then
			mountModel(m, token)
			return true
		end
		return false
	end
	if folder and check(folder:FindFirstChild("Winner")) then return end
	if folder then
		win.waitConn = folder.ChildAdded:Connect(function(m)
			if check(m) and win.waitConn then win.waitConn:Disconnect(); win.waitConn = nil end
		end)
	end
end

