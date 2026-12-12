--[[
	🔨 ShockwaveHammer_Client — le Shockwave Hammer côté joueur
	📍 StarterPlayer ▸ StarterPlayerScripts ▸ ShockwaveHammer_Client   (LocalScript, placé par l'installeur Noel177)

	• TON marteau : sortie, garde à deux mains, course (le marteau traîne à droite), en l'air,
	  REBOND (clic / tap / gâchette / Q / ButtonX / bouton mobile) : tour + salto + pieds sur la masse + saut dans ta direction.
	  Marche AUSSI en l'air (1 fois avant de retoucher le sol). Pendant le vol, tu peux corriger ta direction.
	• Les marteaux des AUTRES : mêmes effets, créés chez toi (rien n'est répliqué par le serveur).
	• Aucune boucle permanente : tout est déclenché par des événements (vitesse, état du perso, marqueurs d'animation).
--]]

local Players               = game:GetService("Players")
local ReplicatedStorage     = game:GetService("ReplicatedStorage")
local RunService            = game:GetService("RunService")
local ContextActionService  = game:GetService("ContextActionService")
local TweenService          = game:GetService("TweenService")
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")

-- [Noel177] réglages + effets dans ReplicatedStorage, remote créé par ShockwaveHammer_Server
local Config = require(ReplicatedStorage:WaitForChild("HAMMER_CONFIG"))
local FX = require(ReplicatedStorage:WaitForChild("HammerFX"))
local remote = ReplicatedStorage:WaitForChild("ShockwaveHammerEvent", 60)
local player = Players.LocalPlayer
local B = Config.Bounce or {}

local function isHammer(t) return t and t:IsA("Tool") and t:GetAttribute("ShockwaveHammer") == true end
local function humanoidOf(c) return c and c:FindFirstChildOfClass("Humanoid") end

-- ════════════════════════════════════════════════════════════════
-- 🎬 animations (IDs de la config, sinon KeyframeSequences en Studio)
-- ════════════════════════════════════════════════════════════════
local KEYS = { "Idle", "Run", "Air", "Equip", "Bounce" }
local PRIO = { Idle = Enum.AnimationPriority.Action, Run = Enum.AnimationPriority.Action, Air = Enum.AnimationPriority.Action,
	Equip = Enum.AnimationPriority.Action2, Bounce = Enum.AnimationPriority.Action4 }
local LOOP = { Idle = true, Run = true, Air = true }
local temp = {}
local function animId(key)
	local id = Config.Animations and Config.Animations[key]
	if type(id) == "number" then id = tostring(id) end
	if type(id) == "string" and id ~= "" then return id:find("rbxassetid://") and id or ("rbxassetid://" .. id) end
	if not RunService:IsStudio() then return nil end
	if temp[key] ~= nil then return temp[key] or nil end
	local f = ReplicatedStorage:FindFirstChild("NpcAnimations")
	f = f and f:FindFirstChild("ShockwaveHammer")
	local kfs = f and f:FindFirstChild("Hammer_" .. key)
	local ok, res = false, nil
	if kfs then ok, res = pcall(function() return KeyframeSequenceProvider:RegisterKeyframeSequence(kfs) end) end
	temp[key] = ok and res or false
	if not ok then warn("🎬 [Hammer] animation « " .. key .. " » introuvable (colle son ID dans HAMMER_CONFIG ▸ Animations)") end
	return ok and res or nil
end

local cur = { tool = nil, tracks = {}, conns = {}, grip = nil, loco = nil, drag = nil }
local trackCache = setmetatable({}, { __mode = "k" })
local function tracksFor(char)
	local t = trackCache[char]
	if t and next(t) then return t end
	t = {}
	local hum = humanoidOf(char)
	local an = hum and (hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 3))
	if an then
		for _, k in ipairs(KEYS) do
			local id = animId(k)
			if id then
				local a = Instance.new("Animation")
				a.AnimationId = id
				local ok, tr = pcall(function() return an:LoadAnimation(a) end)
				if ok and tr then
					tr.Priority = PRIO[k]
					tr.Looped = LOOP[k] == true
					t[k] = tr
					-- [Noel177] sons des mouvements : chaque repère de l'animation joue son son (HAMMER_CONFIG ▸ MarkerSounds)
					local ms = (Config.MarkerSounds or {})[k]
					if type(ms) == "table" then
						for marker, snd in pairs(ms) do
							tr:GetMarkerReachedSignal(marker):Connect(function()
								local tool = cur.tool
								local h = tool and tool.Parent == char and tool:FindFirstChild("Handle")
								if h then FX.Sound(snd, h) end
							end)
						end
					end
				end
			end
		end
	end
	trackCache[char] = t
	return t
end

-- ════════════════════════════════════════════════════════════════
-- 🦴 PRISE INSTANTANÉE : moteur local Torso → Handle (celui du serveur et la soudure RightGrip coupés CHEZ MOI)
-- ════════════════════════════════════════════════════════════════
local lastBounce = -99
local airLeft = 1
local bouncing = false

local function localGrip(tool, char)
	local torso = char:FindFirstChild("Torso")
	local handle = tool:FindFirstChild("Handle")
	if not (torso and handle) then return nil end
	local g = { conns = {} }
	local function mute(j)
		if j:IsA("JointInstance") and j ~= g.motor and (j.Name == "RightGrip" or j.Name == "HammerGrip")
			and (j.Part1 == handle or j.Part0 == handle) then
			pcall(function() j.Enabled = false end)
		end
	end
	local arm = char:FindFirstChild("Right Arm")
	for _, holder in ipairs({ arm, torso }) do
		if holder then
			for _, j in ipairs(holder:GetChildren()) do mute(j) end
			table.insert(g.conns, holder.ChildAdded:Connect(mute))
		end
	end
	local m = Instance.new("Motor6D")
	m.Name = "HammerGripLocal"
	m.C0 = CFrame.new()
	m.C1 = tool:GetAttribute("GripC1") or CFrame.new()
	m.Part0 = torso
	m.Part1 = handle
	m.Parent = torso
	g.motor = m
	return g
end
local function dropGrip()
	local g = cur.grip
	cur.grip = nil
	if not g then return end
	for _, c in ipairs(g.conns) do c:Disconnect() end
	if g.motor then g.motor:Destroy() end
end

-- ════════════════════════════════════════════════════════════════
-- 🏃 GARDE / COURSE / EN L'AIR (changées seulement quand la vitesse ou l'état du perso change)
-- ════════════════════════════════════════════════════════════════
local AIR_STATES = { [Enum.HumanoidStateType.Freefall] = true, [Enum.HumanoidStateType.Jumping] = true,
	[Enum.HumanoidStateType.FallingDown] = true }
local function setLoco(name, speed)
	local trs = cur.tracks
	if name ~= cur.loco then
		for _, k in ipairs({ "Idle", "Run", "Air" }) do
			local tr = trs[k]
			if tr then
				if k == name then tr:Play(0.2) elseif tr.IsPlaying then tr:Stop(0.2) end
			end
		end
		cur.loco = name
		-- [Noel177] la masse racle le sol seulement en courant (son en boucle, s'il est réglé)
		if cur.drag then
			if name == "Run" then
				if not cur.drag.IsPlaying then cur.drag:Play() end
			elseif cur.drag.IsPlaying then cur.drag:Stop() end
		end
	end
	if name == "Run" and trs.Run and speed then
		trs.Run:AdjustSpeed(math.clamp(speed / (Config.RunSpeedRef or 16), 0.6, 1.8))
	end
end
local function updateLoco(hum, speed)
	if not cur.tool then return end
	local st = hum:GetState()
	if AIR_STATES[st] then setLoco("Air")
	elseif (speed or hum.MoveDirection.Magnitude * hum.WalkSpeed) > 0.6 then setLoco("Run", speed or hum.WalkSpeed)
	else setLoco("Idle") end
end

-- ════════════════════════════════════════════════════════════════
-- 💥 REBOND (au sol OU en l'air)
-- ════════════════════════════════════════════════════════════════
local function power()
	local p = (Config.Powers or {})[Config.Power or "Moyen"] or (Config.Powers or {}).Moyen or { Height = 24, Forward = 74 }
	return p.Height or 24, p.Forward or 74
end

local function kickCamera()
	local cam = workspace.CurrentCamera
	if not cam then return end
	if (B.FovKick or 0) > 0 then
		local base = cam:GetAttribute("UIFocusNormalFOV") or cam.FieldOfView
		local tw = TweenService:Create(cam, TweenInfo.new(0.05, Enum.EasingStyle.Quad), { FieldOfView = base + B.FovKick })   -- [Noel177] coup sec
		tw:Play()
		task.delay(0.35, function()
			if math.abs(cam.FieldOfView - (base + B.FovKick)) < 1 then
				TweenService:Create(cam, TweenInfo.new(0.45, Enum.EasingStyle.Quad), { FieldOfView = base }):Play()
			end
		end)
	end
	if (B.Shake or 0) > 0 then
		local t0 = os.clock()
		pcall(function() RunService:UnbindFromRenderStep("HammerShake") end)
		RunService:BindToRenderStep("HammerShake", Enum.RenderPriority.Camera.Value + 1, function()
			local t = os.clock() - t0
			if t > 0.45 then RunService:UnbindFromRenderStep("HammerShake") return end
			local a = B.Shake * math.exp(-t * 8)
			-- [Noel177] secousse en hauteur et en roulis SEULEMENT : la caméra ne tourne jamais à gauche / à droite
			-- (sinon la direction de marche bougeait et le rebond partait de travers)
			cam.CFrame = cam.CFrame * CFrame.Angles(math.noise(t * 30, 1) * a * 0.03, 0, math.noise(t * 30, 5) * a * 0.02)
		end)
	end
end

local function canBounce(char)
	if Config.Enabled == false or not cur.tool or bouncing then return false end
	if not char or cur.tool.Parent ~= char then return false end
	if os.clock() - lastBounce < (B.Cooldown or 3) then return false end
	local hum = humanoidOf(char)
	if not hum or hum.Health <= 0 or hum.Sit or hum.PlatformStand then return false end
	local st = hum:GetState()
	if st == Enum.HumanoidStateType.Climbing or st == Enum.HumanoidStateType.Swimming
		or st == Enum.HumanoidStateType.Seated or st == Enum.HumanoidStateType.Dead then return false end
	for _, a in ipairs(B.BlockedAttributes or {}) do
		if player:GetAttribute(a) == true or char:GetAttribute(a) == true then return false end
	end
	-- [Noel177] en l'air : autorisé (1 fois avant de retoucher le sol) si AirBounce est activé
	if hum.FloorMaterial == Enum.Material.Air and (B.AirBounce == false or airLeft <= 0) then return false end
	return true
end

-- point d'impact : sous la masse du marteau ; rien dessous (en plein vol) → la masse elle-même, air = true
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true
local function groundPoint(char, tool)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local handle = tool and tool:FindFirstChild("Handle")
	local c = handle and handle:FindFirstChild("HeadCenter")
	local from = (c and c.WorldPosition) or (hrp and (hrp.Position + hrp.CFrame.LookVector * 3)) or Vector3.zero
	rayParams.FilterDescendantsInstances = { char, workspace:FindFirstChild("HammerFX_Local") }
	local hit = workspace:Raycast(from + Vector3.new(0, 3, 0), Vector3.new(0, -9, 0), rayParams)
	if hit then return hit.Position, hit.Normal, false end
	return from, Vector3.new(0, 1, 0), true
end

-- direction du rebond : là où tu vas ; presque devant la caméra → PILE devant (pas de petite dérive)
local function flat(v)
	v = Vector3.new(v.X, 0, v.Z)
	return v.Magnitude > 1e-3 and v.Unit or nil
end
local function bounceDir(hum)
	local md = flat(hum.MoveDirection)
	if not md or hum.MoveDirection.Magnitude < 0.1 then return nil end
	local cam = workspace.CurrentCamera
	local fwd = cam and flat(cam.CFrame.LookVector)
	if fwd and math.deg(math.acos(math.clamp(md:Dot(fwd), -1, 1))) <= (B.AimSnap or 14) then return fwd end
	return md
end

-- 🎮 vol du rebond : l'élan est gardé, la vitesse grandit pendant la montée (sous MaxSpeed), et on peut corriger en l'air
local steer = nil
local function stopSteer()
	local s = steer
	steer = nil
	if not s then return end
	if s.conn then s.conn:Disconnect() end
	if s.lv then s.lv:Destroy() end
	if s.att then s.att:Destroy() end
end

local function launch(char, hum, hrp, dir)
	if not hrp.Parent or hum.Health <= 0 then return end
	stopSteer()
	local H, F = power()
	local g = workspace.Gravity
	local maxS = B.MaxSpeed or 112
	local vy = math.min(math.sqrt(2 * g * H), maxS - 1)
	local v0 = hrp.AssemblyLinearVelocity
	local function room(y) return math.sqrt(math.max(0, maxS * maxS - y * y)) end
	hum:ChangeState(Enum.HumanoidStateType.Jumping)
	if not dir then
		-- immobile : saut tout droit (en l'air, on garde l'élan qu'on avait déjà)
		local h = Vector3.new(v0.X, 0, v0.Z)
		if hum.FloorMaterial ~= Enum.Material.Air then h = Vector3.zero end
		if h.Magnitude > room(vy) then h = h.Unit * room(vy) end
		hrp.AssemblyLinearVelocity = Vector3.new(h.X, vy, h.Z)
		return
	end
	hrp.AssemblyLinearVelocity = Vector3.new(dir.X * math.min(F, room(vy)), vy, dir.Z * math.min(F, room(vy)))
	local a = Instance.new("Attachment")
	a.Name = "HammerBounce"
	a.Parent = hrp
	local lv = Instance.new("LinearVelocity")
	lv.Name = "HammerBounce"
	lv.Attachment0 = a
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	lv.PrimaryTangentAxis = Vector3.xAxis
	lv.SecondaryTangentAxis = Vector3.zAxis
	lv.PlaneVelocity = Vector2.new(hrp.AssemblyLinearVelocity.X, hrp.AssemblyLinearVelocity.Z)
	lv.MaxForce = hrp.AssemblyMass * 1200            -- force FINIE : contre un mur, on s'arrête simplement
	lv.Parent = hrp
	local s = { lv = lv, att = a }
	steer = s
	local t0 = os.clock()
	local ft = B.ForwardTime or 0.55
	local turn = math.rad(B.AirSteer or 110)
	local dead = math.rad(B.AirSteerDeadZone or 10)
	local brake = 1
	s.conn = RunService.Heartbeat:Connect(function(dt)
		local t = os.clock() - t0
		if steer ~= s or not hrp.Parent or hum.Health <= 0 or t > 3 then if steer == s then stopSteer() end return end
		local st = hum:GetState()
		if t > 0.15 and (st == Enum.HumanoidStateType.Landed or st == Enum.HumanoidStateType.Running
			or st == Enum.HumanoidStateType.Swimming or st == Enum.HumanoidStateType.Climbing
			or st == Enum.HumanoidStateType.Seated or hum.FloorMaterial ~= Enum.Material.Air) then
			stopSteer()
			return
		end
		-- correction en l'air : on tourne doucement vers où tu vas (rien sous DeadZone : pas de dérive)
		local md = hum.MoveDirection.Magnitude > 0.1 and flat(hum.MoveDirection)
		if md then
			local d = math.clamp(dir:Dot(md), -1, 1)
			if d < -0.35 then
				brake = math.max(0.35, brake - dt * 1.6)       -- tu tires en arrière : on freine
			else
				brake = math.min(1, brake + dt * 1.2)
				local ang = math.acos(d)
				if ang > dead and turn > 0 then
					local sgn = dir:Cross(md).Y >= 0 and 1 or -1
					dir = CFrame.Angles(0, sgn * math.min(ang, turn * dt), 0):VectorToWorldSpace(dir)
					dir = flat(dir) or dir
				end
			end
		end
		local f = t < ft and F or F * (0.65 + 0.35 * math.exp(-(t - ft) * 3))
		local sp = math.min(f * brake, room(hrp.AssemblyLinearVelocity.Y))
		lv.PlaneVelocity = Vector2.new(dir.X * sp, dir.Z * sp)
	end)
end

local function readyLater(tool)
	task.delay(math.max(0, (B.Cooldown or 3) - (os.clock() - lastBounce)), function()
		if cur.tool == tool and tool.Parent == player.Character and os.clock() - lastBounce >= (B.Cooldown or 3) - 0.05 then
			FX.SetReady(tool, true)
			local h = tool:FindFirstChild("Handle")
			if h then FX.Sound("Ready", h) end
		end
	end)
end

local function tryBounce()
	local char = player.Character
	if not canBounce(char) then return end
	local hum = humanoidOf(char)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local inAir = hum.FloorMaterial == Enum.Material.Air
	if inAir then airLeft -= 1 end
	local dir0 = bounceDir(hum)
	lastBounce = os.clock()
	bouncing = true
	local tool = cur.tool
	if remote then remote:FireServer("Bounce", dir0 or Vector3.zero) end
	local tr = cur.tracks.Bounce
	if tr then
		tr:Play(0.05)
		-- [Noel177] en l'air le salto est un peu plus rapide (l'impact arrive avant de toucher le sol)
		if inAir then pcall(function() tr:AdjustSpeed(1.35) end) end
	end
	FX.SetReady(tool, false)
	FX.Swing(tool, true)
	FX.SpeedLines(tool, inAir and 0.8 or 1.05)
	local done, hopped, jumped = false, false, false
	local conns = {}
	local function clear() for _, c in ipairs(conns) do c:Disconnect() end conns = {} end
	-- [Noel177] 💥 pieds SUR la masse : onde de choc + propulsion (au sol, ou en plein vol)
	local function slam()
		if done then return end
		done = true
		clear()
		if tr then
			pcall(function()
				local at = B.SlamDelay or 0.8
				if tr.TimePosition < at then tr.TimePosition = at end
				tr:AdjustSpeed(1)
			end)
		end
		if not hrp.Parent or hum.Health <= 0 then bouncing = false return end
		-- la direction est reprise AU MOMENT de l'impact (tu as pu corriger pendant le salto)
		local dir = bounceDir(hum) or dir0
		launch(char, hum, hrp, dir)
		local p, n, air = groundPoint(char, tool)
		FX.Splash(tool, p, n, true, air)
		FX.Flying(tool, 1.6)
		kickCamera()
		task.delay(0.9, function() bouncing = false end)
		readyLater(tool)
	end
	-- [Noel177] le saut du salto arrière (juste après la pirouette) ; en l'air : petite remontée pour faire le salto
	local function hop()
		if hopped or done then return end
		hopped = true
		if not hrp.Parent or hum.Health <= 0 then return end
		local airNow = hum.FloorMaterial == Enum.Material.Air
		local hh = airNow and (B.AirHop or 4) or (B.HopHeight or 5)
		if hh <= 0 then return end
		local v = hrp.AssemblyLinearVelocity
		jumped = true
		if not airNow then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
		hrp.AssemblyLinearVelocity = Vector3.new(v.X, math.sqrt(2 * workspace.Gravity * hh), v.Z)
	end
	-- on (re)touche le sol pendant le salto : l'impact part tout de suite, pieds sur la masse
	local t0 = os.clock()
	table.insert(conns, hum.StateChanged:Connect(function(_, new)
		if (jumped or inAir) and os.clock() - t0 > 0.12
			and (new == Enum.HumanoidStateType.Landed or new == Enum.HumanoidStateType.Running) then slam() end
	end))
	if tr then
		table.insert(conns, tr:GetMarkerReachedSignal("Hop"):Connect(hop))
		table.insert(conns, tr:GetMarkerReachedSignal("Slam"):Connect(function()
			if done then return end
			-- encore en l'air après le saut du salto au sol : l'animation attend, pieds sur la masse, impact à l'atterrissage
			if jumped and not inAir and hum.FloorMaterial == Enum.Material.Air then
				pcall(function() tr:AdjustSpeed(0) end)
			else
				slam()                                     -- au sol, ou rebond lancé en l'air : impact en plein vol
			end
		end))
	end
	task.delay(inAir and (B.HopAt or 0.2) / 1.35 or (B.HopAt or 0.2), hop)
	if not tr and inAir then task.delay((B.SlamDelay or 0.8) / 1.35, slam) end
	task.delay((B.SlamDelay or 0.8) + 0.9, slam)        -- filet de sécurité (chute très longue, plafond, etc.)
end

local function onBounceAction(_, state)
	if state == Enum.UserInputState.Begin then tryBounce() end
	return Enum.ContextActionResult.Pass
end

-- les rebonds des AUTRES joueurs : mêmes effets, créés chez moi
if remote then
	remote.OnClientEvent:Connect(function(kind, who, dir)
		if kind == "FX" and typeof(who) == "Instance" and who:IsA("Player") and who ~= player then
			local c = who.Character
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			local cam = workspace.CurrentCamera
			if not hrp or (cam and (hrp.Position - cam.CFrame.Position).Magnitude > (Config.OthersFXDistance or 120)) then return end
			local hum = humanoidOf(c)
			local airStart = hum and hum.FloorMaterial == Enum.Material.Air
			for _, t in ipairs(c:GetChildren()) do
				if isHammer(t) then
					if not FX.Get(t) then FX.Attach(t, false) end
					FX.SetReady(t, false)
					FX.Swing(t, false)
					FX.SpeedLines(t, 0.9)
					local d = (B.SlamDelay or 0.8) / (airStart and 1.35 or 1)
					task.delay(d, function()
						if t.Parent == c then
							local p, n, air = groundPoint(c, t)
							FX.Splash(t, p, n, false, air)
							FX.Flying(t, 1.6)
						end
					end)
					task.delay(B.Cooldown or 3, function() if t.Parent == c then FX.SetReady(t, true, true) end end)
					break
				end
			end
		end
	end)
end

-- ════════════════════════════════════════════════════════════════
-- 🧍 SORTIR / RANGER MON MARTEAU
-- ════════════════════════════════════════════════════════════════
local function unequip()
	for _, c in ipairs(cur.conns) do c:Disconnect() end
	cur.conns = {}
	for _, tr in pairs(cur.tracks) do pcall(function() tr:Stop(0.15) end) end
	cur.tracks = {}
	cur.tool = nil
	cur.loco = nil
	if cur.drag then cur.drag:Destroy() ; cur.drag = nil end
	dropGrip()
	pcall(function() ContextActionService:UnbindAction("HammerBounce") end)
end

local function ghostTool(tool)
	for _, p in ipairs(tool:GetDescendants()) do
		if p:IsA("BasePart") then p.CanCollide = false ; p.Massless = true end
	end
end

local function equip(tool, char)
	unequip()
	cur.tool = tool
	ghostTool(tool)
	cur.grip = localGrip(tool, char)
	if cur.tool ~= tool then return end
	cur.tracks = tracksFor(char)
	if cur.tool ~= tool or tool.Parent ~= char then
		if cur.tool == tool then unequip() end
		return
	end
	local hum = humanoidOf(char)
	cur.drag = FX.Loop("DragLoop", tool:FindFirstChild("Handle"))
	if hum then
		updateLoco(hum)
		table.insert(cur.conns, hum.Running:Connect(function(speed) updateLoco(hum, speed) end))
		table.insert(cur.conns, hum.StateChanged:Connect(function(_, new)
			-- [Noel177] son d'atterrissage, marteau en main
			if new == Enum.HumanoidStateType.Landed and cur.tool == tool then
				local h = tool:FindFirstChild("Handle")
				if h then FX.Sound("Land", h) end
			end
			updateLoco(hum)
		end))
	end
	if cur.tracks.Equip then cur.tracks.Equip:Play(0.05) end
	FX.Equip(tool, true)
	-- [Noel177] 🔋 effet « rechargé » sur la masse : prêt tout de suite, ou dès que la recharge est finie
	local readyNow = os.clock() - lastBounce >= (B.Cooldown or 3)
	FX.SetReady(tool, readyNow, true)
	if not readyNow then readyLater(tool) end
	table.insert(cur.conns, tool.Activated:Connect(tryBounce))
	local keys = B.Keys or {}
	if #keys > 0 or B.MobileButton then
		ContextActionService:BindAction("HammerBounce", onBounceAction, B.MobileButton == true, table.unpack(keys))
		pcall(function()
			ContextActionService:SetTitle("HammerBounce", "BOUNCE")
			ContextActionService:SetPosition("HammerBounce", UDim2.new(1, -170, 1, -150))
		end)
	end
end

-- ════════════════════════════════════════════════════════════════
-- 👀 TOUS LES MARTEAUX (effets chez moi pour chaque joueur)
-- ════════════════════════════════════════════════════════════════
local function watchCharacter(plr, char)
	local mine = (plr == player)
	char.ChildAdded:Connect(function(t)
		if not isHammer(t) then return end
		-- les pièces d'un marteau d'un autre joueur arrivent par le réseau : on attend la poignée
		if not t:FindFirstChild("Handle") then t:WaitForChild("Handle", 5) end
		if t.Parent ~= char then return end
		FX.Attach(t, mine)
		if mine then task.spawn(equip, t, char) else FX.Equip(t, false) end
	end)
	char.ChildRemoved:Connect(function(t)
		if not isHammer(t) then return end
		FX.Detach(t)
		if mine and cur.tool == t then unequip() end
	end)
	for _, t in ipairs(char:GetChildren()) do
		if isHammer(t) then
			FX.Attach(t, mine)
			if mine then task.spawn(equip, t, char) end
		end
	end
	if mine then
		if cur.tool and cur.tool.Parent ~= char then unequip() end
		task.spawn(function() if char.Parent and not trackCache[char] then tracksFor(char) end end)
		local hum = char:WaitForChild("Humanoid", 10)
		if hum then
			hum.Died:Connect(function()
				if cur.tool and cur.tool:IsDescendantOf(char) then unequip() end
			end)
			hum.StateChanged:Connect(function(_, new)
				if new == Enum.HumanoidStateType.Landed or new == Enum.HumanoidStateType.Running then airLeft = 1 end
			end)
		end
	end
end

local function watchPlayer(plr)
	plr.CharacterAdded:Connect(function(c) watchCharacter(plr, c) end)
	if plr.Character then watchCharacter(plr, plr.Character) end
end
Players.PlayerAdded:Connect(watchPlayer)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(watchPlayer, p) end
