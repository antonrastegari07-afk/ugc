-- [Fixes128] 🏆 ROUND WINNER réparé :
--   • perso COMPLET : on attend que le modèle soit entièrement arrivé du serveur (plus aucun
--     morceau qui arrive pendant 0,3 s), puis que ses textures / meshes soient chargées, AVANT de
--     l'afficher (la photo de l'avatar reste affichée pendant ce temps) ;
--   • bras NATURELS : plus la pose « arme de jeu » (bras soudés → tordus) ; l'arme est tenue
--     comme un outil Roblox normal (bras droit devant), bras gauche le long du corps ;
--   • IDLE : il respire doucement et tourne lentement sur lui-même (réglages IDLE ci-dessous).
local IDLE = { SpinDegPerSec = 22, BreathSpeed = 1.6, BreathHeight = 0.05, ArmSway = 2.5 }
local ContentProvider = game:GetService("ContentProvider")

local function naturalArms(m)
	local torso = m:FindFirstChild("Torso")
	if not torso then return end
	for _, n in ipairs({ "LeftArmWeld", "RightArmWeld" }) do
		local w = torso:FindFirstChild(n)
		if w then w:Destroy() end
	end
	local base = {}
	for side, armName in pairs({ ["Left Shoulder"] = "Left Arm", ["Right Shoulder"] = "Right Arm" }) do
		local j = torso:FindFirstChild(side)
		local arm = m:FindFirstChild(armName)
		if j and j:IsA("Motor6D") and arm then
			j.Part1 = arm
			j.Transform = CFrame.identity
			local c0 = j.C0
			if side == "Right Shoulder" and m:FindFirstChild("WinnerWeapon") then
				c0 = c0 * CFrame.Angles(0, 0, math.rad(90))   -- prise d'outil R6 : bras droit devant
			end
			j.C0 = c0
			base[j] = c0
		end
	end
	return base
end

local function startIdle(m, base)
	if win.anim then win.anim:Disconnect(); win.anim = nil end
	local t0 = os.clock()
	win.anim = RunService.RenderStepped:Connect(function()
		if not m.Parent then if win.anim then win.anim:Disconnect(); win.anim = nil end return end
		if not voteGui.Enabled or not winCol.Visible then return end   -- écran caché : rien à calculer
		local t = os.clock() - t0
		local b = math.sin(t * IDLE.BreathSpeed * math.pi)
		m:PivotTo(CFrame.new(0, b * IDLE.BreathHeight, 0) * CFrame.Angles(0, math.rad(IDLE.SpinDegPerSec) * t, 0))
		if base then
			local sway = math.rad(IDLE.ArmSway) * b
			for j, c0 in pairs(base) do
				if j.Parent then
					local s = (j.Name == "Left Shoulder") and -1 or 1
					j.C0 = c0 * CFrame.Angles(0, 0, sway * s * 0.5)
				end
			end
		end
	end)
end

local function mountModel(src, token)
	if token ~= win.token or win.model then return end
	local ok, m = pcall(function() return src:Clone() end)
	if not ok or not m then return end
	local root = m:FindFirstChild("HumanoidRootPart")
	if root then m.PrimaryPart = root; root.Anchored = true end
	m:PivotTo(CFrame.new())   -- regarde vers la caméra (côté -Z)
	local base = naturalArms(m)
	win.model = m
	-- textures / meshes chargés AVANT d'afficher (max 5 s)
	task.spawn(function()
		local done = false
		task.delay(5, function() done = true end)
		task.spawn(function()
			pcall(function() ContentProvider:PreloadAsync({ m }) end)
			done = true
		end)
		while not done do task.wait(0.05) end
		if token ~= win.token or win.model ~= m then m:Destroy() return end
		m.Parent = winWorld
		startIdle(m, base)
		win.t0 = os.clock()
		TweenService:Create(winPhoto, TweenInfo.new(0.25), { ImageTransparency = 1 }):Play()
		TweenService:Create(winVP, TweenInfo.new(0.3), { ImageTransparency = 0 }):Play()
		if win.conn then win.conn:Disconnect(); win.conn = nil end
		sceneLoop()
	end)
end

-- modèle arrivé du serveur : on attend qu'il soit COMPLET (plus rien n'arrive pendant 0,3 s, max 3 s)
local function settleThenMount(src, token)
	task.spawn(function()
		local last, stable, t0 = -1, 0, os.clock()
		while token == win.token and src.Parent and os.clock() - t0 < 3 do
			local n = #src:GetDescendants()
			if n == last then stable += 0.1 else stable = 0; last = n end
			if stable >= 0.3 then break end
			task.wait(0.1)
		end
		if token == win.token and src.Parent then mountModel(src, token) end
	end)
end

local function waitModel(info, token)
	local folder = ReplicatedStorage:FindFirstChild("CombatRoundWinner")
	local function check(m)
		if token ~= win.token then return true end
		if m and m.Name == "Winner" and m:GetAttribute("Round") == info.round then
			settleThenMount(m, token)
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

