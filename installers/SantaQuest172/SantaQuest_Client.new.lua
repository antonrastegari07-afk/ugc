--[[
	🎅 SantaQuest_Client — la partie « joueur » des quêtes de Santa   [SantaQuest172]
	📍 ServerScriptService ▸ SantaQuest   (LocalScript, Disabled = rien à changer)
	   Le serveur le copie dans le PlayerGui des joueurs qui ont accès aux quêtes.

	Ce qu'il fait (tout est LOCAL, chaque joueur voit SES rennes et SES cadeaux) :
	  • 🦌 les rennes perdus attendent dans leur cachette (ils regardent autour d'eux, petite lueur, contour quand tu es près)
	    prompt [E] « Bring home » → le serveur VÉRIFIE → le renne saute et s'envole vers Santa dans une traînée d'étoiles
	  • 🎁 les cadeaux brillent autour du Santa le plus proche ; tu passes dessus → ils sautent dans la hotte sur ton dos
	    petite plaque « SANTA'S SACK  4 / 30 » à côté de la hotte ; hotte pleine → repère au-dessus de Santa + « Give Gifts »
	  • 🎄 quête des rennes finie : le grand sapin reste illuminé chez toi
	⚠️ Le client ne décide JAMAIS rien : il demande, le serveur répond.
	💤 Rien ne tourne quand il n'y a rien à faire : la boucle d'animation ne vit que s'il y a des rennes / cadeaux / une hotte.
--]]

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")

local player = Players.LocalPlayer
local ROOT   = script.Parent                       -- ScreenGui « SantaQuestClient »
local ASSETS = ROOT:FindFirstChild("Assets")
local FX     = require(ROOT:WaitForChild("SantaCinematics"))

-- ════════════════════════════════════════════════════════════════
-- ⚙️ RÉGLAGES VISUELS (le reste vient du serveur)
-- ════════════════════════════════════════════════════════════════
local UI = {
	FontTitle = Enum.Font.FredokaOne,
	ShowRadius = 260,                    -- au-delà, les rennes ne bougent plus et leurs effets sont coupés (perf)
	-- 🦌 les rennes
	DeerScale = 1,                       -- taille du renne (× ton modèle Assets ▸ Reindeer, ou le renne dessiné)
	SwaySpeed = 0.45, SwayAngle = 0.35,  -- il regarde autour de lui (radians)
	LightRange = 9, LightBrightness = 0.8,
	Stars = 3,
	OutlineDistance = 22,
	OutlineColor = Color3.fromRGB(255, 236, 170),
	PromptAction = "Bring home", PromptObject = "Lost Reindeer",
	PromptHold = 0.35,
	PromptDistance = 12,                 -- (le serveur accepte jusqu'à PickupRadius + 3)
}

local C_RED   = Color3.fromRGB(222, 48, 58)
local C_DRED  = Color3.fromRGB(120, 12, 24)
local C_GOLD  = Color3.fromRGB(255, 214, 90)
local C_GREEN = Color3.fromRGB(80, 200, 110)
local C_SNOW  = Color3.fromRGB(236, 246, 255)

local stateRF  = ReplicatedStorage:WaitForChild("SantaState", 30)
local actionRE = ReplicatedStorage:WaitForChild("SantaAction", 30)
local toastRE  = ReplicatedStorage:WaitForChild("SantaToast", 30)
if not (stateRF and actionRE and toastRE) then
	warn("[SantaQuest] remotes introuvables (SantaQuest_Server absent ?)")
	return
end

ROOT.IgnoreGuiInset = true
ROOT.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ROOT.DisplayOrder = 30
pcall(function() ROOT.ScreenInsets = Enum.ScreenInsets.None end)

-- ════════════════════════════════════════════════════════════════
-- 🧰 OUTILS
-- ════════════════════════════════════════════════════════════════
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function tween(o, t, props, style, dir, delay)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out, 0, false, delay or 0), props)
	tw:Play()
	return tw
end
local function corner(o, r) return new("UICorner", { CornerRadius = r or UDim.new(0, 12) }, o) end
local function smooth(u) u = math.clamp(u, 0, 1) return u * u * (3 - 2 * u) end
local function seq(...)
	local cs = { ... }
	if #cs == 1 then return ColorSequence.new(cs[1]) end
	local kp = {}
	for i, c in ipairs(cs) do table.insert(kp, ColorSequenceKeypoint.new((i - 1) / (#cs - 1), c)) end
	return ColorSequence.new(kp)
end
local function nseq(...)
	local kp = {}
	for _, p in ipairs({ ... }) do table.insert(kp, NumberSequenceKeypoint.new(p[1], p[2])) end
	return NumberSequence.new(kp)
end
local function hrp()
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not h or h.Health <= 0 then return nil end
	return c:FindFirstChild("HumanoidRootPart")
end
local function inDialog() return player:GetAttribute("InNpcDialog") == true end
local function anchorAll(m)
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false
		elseif d:IsA("LuaSourceContainer") or d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
			d:Destroy()
		end
	end
	m.PrimaryPart = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
	return m
end

-- ── 🎅 les Santa du monde (recherche légère : enfants et petits-enfants du Workspace, gardée 10 s) ──
local santaMatch = { Name = "Santa Claus", Attribute = "SantaClaus" }
local santaCache, santaAt = {}, -100
local function isSanta(m)
	return m:IsA("Model") and ((santaMatch.Attribute and m:GetAttribute(santaMatch.Attribute) ~= nil)
		or (santaMatch.Name and m.Name == santaMatch.Name)) and m:FindFirstChild("HumanoidRootPart") ~= nil
end
local function santaModels(force)
	if not force and os.clock() - santaAt < 10 then
		local okAll = true
		for _, m in ipairs(santaCache) do if not m.Parent then okAll = false break end end
		if okAll then return santaCache end
	end
	santaAt = os.clock()
	local list = {}
	for _, c in ipairs(workspace:GetChildren()) do
		if isSanta(c) then table.insert(list, c)
		elseif c:IsA("Folder") or c:IsA("Model") then
			for _, g in ipairs(c:GetChildren()) do
				if isSanta(g) then table.insert(list, g) end
			end
		end
	end
	santaCache = list
	return list
end
local function nearestSantaModel()
	local r = hrp()
	local best, bd
	for _, m in ipairs(santaModels()) do
		local root = m.Parent and m:FindFirstChild("HumanoidRootPart")
		if root then
			local d = r and (root.Position - r.Position).Magnitude or 0
			if not bd or d < bd then best, bd = m, d end
		end
	end
	return best
end

-- ════════════════════════════════════════════════════════════════
-- 💤 UNE SEULE BOUCLE, ET SEULEMENT QUAND IL Y A QUELQUE CHOSE À ANIMER
-- ════════════════════════════════════════════════════════════════
local steppers = {}      -- [nom] = function(dt, now) → true tant qu'il reste du travail
local loopConn
local function ensureLoop()
	if loopConn then return end
	loopConn = RunService.Heartbeat:Connect(function(dt)
		local now = os.clock()
		local busy = false
		for _, fn in pairs(steppers) do
			local ok, more = pcall(fn, dt, now)
			if not ok then warn("[SantaQuest] " .. tostring(more)) elseif more then busy = true end
		end
		if not busy then loopConn:Disconnect() ; loopConn = nil end
	end)
end

-- ════════════════════════════════════════════════════════════════
-- 📡 ÉTAT (lu sur le serveur — jamais inventé ici)
-- ════════════════════════════════════════════════════════════════
local view = nil
local deerQuest = nil      -- view.active si c'est la quête des rennes
local fetching = false
local pollPlanned = false
local freshPending = false
local refreshDeer, celebrateAll, hintBanner, treeSync -- fwd
local giftHook = {}

local fetch
local function schedulePoll()
	if pollPlanned or not (view and view.active) then return end
	pollPlanned = true
	task.delay(6, function()
		pollPlanned = false
		if ROOT.Parent then fetch() end
	end)
end

fetch = function()
	if fetching then return end
	fetching = true
	local ok, res = pcall(function() return stateRF:InvokeServer() end)
	fetching = false
	if not ok or type(res) ~= "table" or res.loading then return end
	if res.hidden then view, deerQuest = nil, nil
	else
		view = res
		if type(res.SantaMatch) == "table" then santaMatch = res.SantaMatch end
		deerQuest = (res.active and res.active.Goal and res.active.Goal.Type == "reindeer") and res.active or nil
	end
	refreshDeer()
	if giftHook.view then giftHook.view(view) end
	treeSync()
	schedulePoll()
end

-- ════════════════════════════════════════════════════════════════
-- 🦌 LES RENNES PERDUS
-- ════════════════════════════════════════════════════════════════
local worldFolder
local function world()
	if not worldFolder or not worldFolder.Parent then
		worldFolder = new("Folder", { Name = "SantaQuestReindeer" }, workspace)
	end
	return worldFolder
end

-- renne dessiné (si tu n'as pas encore mis ton modèle dans SantaQuest ▸ Assets ▸ Reindeer)
local function fallbackDeer()
	local m = new("Model", { Name = "Reindeer" })
	local fur, dark, tan = Color3.fromRGB(140, 92, 56), Color3.fromRGB(70, 44, 26), Color3.fromRGB(214, 186, 140)
	local function part(name, size, cf, col, shape, mat)
		return new("Part", { Name = name, Size = size, CFrame = cf, Color = col, Material = mat or Enum.Material.SmoothPlastic,
			Shape = shape or Enum.PartType.Block, TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth }, m)
	end
	local root = part("Root", Vector3.new(0.4, 0.4, 0.4), CFrame.new(0, 0, 0), fur)
	root.Transparency = 1
	m.PrimaryPart = root
	part("Body", Vector3.new(1.6, 1.5, 2.8), CFrame.new(0, 2.35, 0), fur, Enum.PartType.Ball)
	part("Belly", Vector3.new(1.3, 1.0, 2.0), CFrame.new(0, 2.05, 0), tan, Enum.PartType.Ball)
	for _, p in ipairs({ { -0.5, -0.9 }, { 0.5, -0.9 }, { -0.5, 0.9 }, { 0.5, 0.9 } }) do
		part("Leg", Vector3.new(0.32, 1.75, 0.32), CFrame.new(p[1], 0.95, p[2]), fur)
		part("Hoof", Vector3.new(0.36, 0.3, 0.4), CFrame.new(p[1], 0.15, p[2]), dark)
	end
	part("Neck", Vector3.new(0.55, 1.3, 0.55), CFrame.new(0, 3.2, -1.15) * CFrame.Angles(math.rad(-30), 0, 0), fur)
	part("Head", Vector3.new(0.9, 0.85, 1.0), CFrame.new(0, 3.85, -1.5), fur, Enum.PartType.Ball)
	part("Snout", Vector3.new(0.55, 0.5, 0.7), CFrame.new(0, 3.7, -2.0), tan, Enum.PartType.Ball)
	part("Nose", Vector3.new(0.26, 0.26, 0.26), CFrame.new(0, 3.75, -2.35), Color3.fromRGB(40, 22, 18), Enum.PartType.Ball)
	part("EyeL", Vector3.new(0.14, 0.14, 0.14), CFrame.new(-0.26, 4.0, -1.92), Color3.new(0, 0, 0), Enum.PartType.Ball)
	part("EyeR", Vector3.new(0.14, 0.14, 0.14), CFrame.new(0.26, 4.0, -1.92), Color3.new(0, 0, 0), Enum.PartType.Ball)
	part("EarL", Vector3.new(0.18, 0.45, 0.25), CFrame.new(-0.48, 4.1, -1.35) * CFrame.Angles(0, 0, math.rad(55)), fur)
	part("EarR", Vector3.new(0.18, 0.45, 0.25), CFrame.new(0.48, 4.1, -1.35) * CFrame.Angles(0, 0, math.rad(-55)), fur)
	for _, s in ipairs({ -1, 1 }) do      -- bois (branches)
		part("Antler", Vector3.new(0.14, 1.0, 0.14), CFrame.new(0.3 * s, 4.65, -1.4) * CFrame.Angles(0, 0, math.rad(-25 * s)), tan)
		part("Antler", Vector3.new(0.12, 0.55, 0.12), CFrame.new(0.62 * s, 5.0, -1.4) * CFrame.Angles(0, 0, math.rad(-70 * s)), tan)
		part("Antler", Vector3.new(0.12, 0.5, 0.12), CFrame.new(0.42 * s, 5.2, -1.55) * CFrame.Angles(math.rad(25), 0, math.rad(-10 * s)), tan)
	end
	part("Tail", Vector3.new(0.35, 0.35, 0.35), CFrame.new(0, 2.7, 1.45), C_SNOW, Enum.PartType.Ball)
	part("Collar", Vector3.new(0.75, 0.22, 0.75), CFrame.new(0, 3.0, -1.0) * CFrame.Angles(math.rad(-30), 0, 0), C_RED, Enum.PartType.Cylinder)
	part("Bell", Vector3.new(0.34, 0.34, 0.34), CFrame.new(0, 2.75, -1.42), C_GOLD, Enum.PartType.Ball, Enum.Material.Metal)
	return m
end

local deer = {}          -- [i] = rec
local pending = {}       -- [i] = os.clock() de la demande au serveur
local flying = {}        -- rennes qui s'envolent (ils finissent leur vol même si la quête change)

local onPrompt  -- fwd
local function buildDeer(i, cf)
	local tpl = ASSETS and ASSETS:FindFirstChild("Reindeer")
	local m = anchorAll(tpl and tpl:Clone() or fallbackDeer())
	m.Name = "Reindeer" .. i
	if UI.DeerScale ~= 1 then pcall(function() m:ScaleTo(m:GetScale() * UI.DeerScale) end) end
	-- le bas du modèle sur la cachette (le pivot d'un modèle à toi peut être au centre)
	local okB, bcf, bsz = pcall(function() return m:GetBoundingBox() end)
	local lift = 0
	if okB then lift = m:GetPivot().Position.Y - (bcf.Position.Y - bsz.Y / 2) end
	local base = cf * CFrame.new(0, lift, 0)
	m:PivotTo(base)
	m.Parent = world()
	local size = okB and bsz or Vector3.new(2, 5, 3)
	local rec = { i = i, model = m, base = base, state = "idle", t = math.random() * 10, outline = 0, size = size }
	local mid = new("Part", { Name = "DeerFx", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1,
		Size = Vector3.new(size.X, size.Y * 0.8, size.Z), CFrame = base * CFrame.new(0, size.Y / 2 - lift, 0), CastShadow = false }, m)
	rec.mid = mid
	rec.light = new("PointLight", { Color = Color3.fromRGB(255, 226, 170), Range = UI.LightRange, Brightness = UI.LightBrightness,
		Shadows = false }, mid)
	rec.stars = new("ParticleEmitter", { Texture = FX.Tex("Star"), Rate = UI.Stars, LightEmission = 1, LightInfluence = 0,
		Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(0.1, 0.4), SpreadAngle = Vector2.new(180, 180),
		Size = nseq({ 0, 0 }, { 0.4, 0.2 }, { 1, 0 }), Color = seq(Color3.new(1, 1, 1), C_GOLD), ZOffset = 0.4 }, mid)
	pcall(function() rec.stars.Brightness = 2.5 end)
	pcall(function() rec.stars.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume end)
	rec.hl = new("Highlight", { Name = "DeerOutline", Adornee = m, FillColor = Color3.new(1, 1, 1), FillTransparency = 1,
		OutlineColor = UI.OutlineColor, OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.Occluded, Enabled = false }, m)
	rec.prompt = new("ProximityPrompt", { Name = "BringHome", ActionText = UI.PromptAction, ObjectText = UI.PromptObject,
		HoldDuration = UI.PromptHold, MaxActivationDistance = UI.PromptDistance, RequiresLineOfSight = false,
		KeyboardKeyCode = Enum.KeyCode.E, Style = Enum.ProximityPromptStyle.Default, Enabled = true }, mid)
	rec.prompt.Triggered:Connect(function() onPrompt(rec) end)
	rec.parts = {}
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then rec.parts[d] = d.Transparency end end
	return rec
end

local function setAlpha(rec, a)
	for p, base in pairs(rec.parts) do
		if p.Parent then p.Transparency = base + (1 - base) * (1 - a) end
	end
end

local function removeDeer(i, puff)
	local rec = deer[i]
	if not rec then return end
	deer[i] = nil
	if puff and rec.mid and rec.mid.Parent then FX.Puff(rec.mid.Position, 0.6) end
	if rec.model then rec.model:Destroy() end
end

local deerStep  -- fwd
local function spawnDeer(i, cf, fancy)
	local rec = buildDeer(i, cf)
	deer[i] = rec
	if fancy then
		setAlpha(rec, 0)
		rec.state = "appear"
		rec.appearT = os.clock() + (i - 1) * 0.18
		task.delay((i - 1) * 0.18, function()
			if deer[i] == rec then FX.Puff(rec.mid.Position, 0.7) end
		end)
	end
	steppers.deer = deerStep
	ensureLoop()
end

refreshDeer = function()
	local want = {}
	if deerQuest and deerQuest.Reindeer then
		for _, rd in ipairs(deerQuest.Reindeer) do
			if not rd.Got and type(rd.P) == "table" then
				local r = type(rd.R) == "table" and rd.R or { 0, 0 }
				want[rd.I] = CFrame.new(rd.P[1], rd.P[2], rd.P[3]) * CFrame.fromOrientation(r[1] or 0, rd.Y or 0, r[2] or 0)
			end
		end
	end
	if freshPending and inDialog() then return end     -- on attend la fin de la discussion
	local fresh = freshPending
	for i, rec in pairs(deer) do
		if not want[i] and rec.state ~= "fly" then removeDeer(i, false) end
	end
	local spawned = 0
	for i, cf in pairs(want) do
		if not deer[i] and not pending[i] then spawnDeer(i, cf, fresh) ; spawned += 1 end
	end
	if fresh and deerQuest then
		freshPending = false
		if spawned > 0 then task.delay(0.3, function() hintBanner("The reindeer are hiding!", "They glow a little. Look around 🦌") end) end
	end
end

-- ✋ prompt : on DEMANDE au serveur (c'est lui qui vérifie tout) ; le renne relève la tête en attendant
onPrompt = function(rec)
	local i = rec.i
	local now = os.clock()
	if deer[i] ~= rec or rec.state ~= "idle" or pending[i] or (rec.cool and now < rec.cool) or inDialog() then return end
	pending[i] = now
	actionRE:FireServer("reindeer", i)
	rec.state = "wait"
	rec.waitT0 = now
	rec.prompt.Enabled = false
	FX.Sound("Bell", rec.mid, 0.5)
	tween(rec.light, 0.5, { Brightness = 1.6, Range = UI.LightRange + 3 })
	tween(rec.hl, 0.3, { OutlineTransparency = 0, FillTransparency = 0.8 })
	rec.stars.Rate = UI.Stars * 5
end

-- ✅ le serveur dit oui : le renne saute et s'envole vers Santa
local function launchDeer(i, data)
	local rec = deer[i]
	pending[i] = nil
	if not rec then return end
	deer[i] = nil
	rec.state = "fly"
	rec.flyT0 = os.clock()
	rec.from = rec.model:GetPivot()
	rec.data = data
	local santa = nearestSantaModel()
	local sr = santa and santa:FindFirstChild("HumanoidRootPart")
	local dir = sr and (sr.Position - rec.from.Position) * Vector3.new(1, 0, 1) or rec.from.LookVector * Vector3.new(1, 0, 1)
	if dir.Magnitude < 1 then dir = Vector3.new(0, 0, -1) end
	rec.dir = dir.Unit
	rec.prompt:Destroy()
	rec.hl.Enabled = true
	rec.hl.OutlineTransparency = 0.2
	-- ✨ traînée d'étoiles dorées pendant le vol
	rec.trail = new("ParticleEmitter", { Texture = FX.Tex("Star"), Rate = 45, LightEmission = 1, LightInfluence = 0,
		Lifetime = NumberRange.new(0.8, 1.3), Speed = NumberRange.new(0.5, 1.5), SpreadAngle = Vector2.new(180, 180),
		Size = nseq({ 0, 0.5 }, { 1, 0 }), Color = seq(Color3.new(1, 1, 1), C_GOLD, C_RED), ZOffset = 0.5 }, rec.mid)
	pcall(function() rec.trail.Brightness = 3 end)
	FX.Sound("Jingle", rec.mid, 0.6)
	FX.Sparkle(rec.mid.Position, 18, seq(Color3.new(1, 1, 1), C_GOLD), 6)
	table.insert(flying, rec)
	steppers.deer = deerStep
	ensureLoop()
	local char = player.Character
	if char then   -- ton perso s'illumine une seconde
		local h = new("Highlight", { Name = "DeerGlow", Adornee = char, FillColor = Color3.fromRGB(255, 226, 160), FillTransparency = 0.5,
			OutlineColor = Color3.new(1, 1, 1), OutlineTransparency = 0.1, DepthMode = Enum.HighlightDepthMode.Occluded }, char)
		tween(h, 0.9, { FillTransparency = 1, OutlineTransparency = 1 })
		task.delay(1, function() h:Destroy() end)
	end
	if data and data.AllFound then
		task.delay(1.2, function() celebrateAll("ALL REINDEER FOUND!", "Go tell Santa 🎅") end)
	elseif data and data.Count then
		task.delay(0.6, function()
			hintBanner(("%s %s is back!"):format(tostring(data.Icon or "🦌"), tostring(data.Name or "A reindeer")),
				("%d / %d reindeer found"):format(data.Count, data.Total or 6))
		end)
	end
end

-- ❌ refusé : il secoue la tête, on réessaie dans 2,5 s
local function refuseDeer(i)
	local rec = deer[i]
	pending[i] = nil
	if not rec or rec.state == "fly" then return end
	rec.state = "idle"
	rec.cool = os.clock() + 2.5
	rec.shakeT0 = os.clock()
	rec.stars.Rate = UI.Stars
	tween(rec.light, 0.6, { Brightness = UI.LightBrightness, Range = UI.LightRange })
	tween(rec.hl, 0.4, { FillTransparency = 1 })
end

local FLY_T = 2.2
deerStep = function(dt, now)
	local r = hrp()
	local me = r and r.Position
	local talking = inDialog()
	local any = false
	for i, rec in pairs(deer) do
		if not rec.model.Parent then deer[i] = nil continue end
		any = true
		rec.t += dt
		local d = me and (me - rec.base.Position).Magnitude or math.huge
		local far = d > UI.ShowRadius
		if far ~= rec.far then
			rec.far = far
			rec.light.Enabled = not far
			rec.stars.Enabled = not far
		end
		if far then continue end
		local t = rec.t
		-- 🦌 il regarde autour de lui (doucement), respire, et secoue la tête si refusé
		local yaw = math.sin(t * UI.SwaySpeed) * UI.SwayAngle + math.sin(t * UI.SwaySpeed * 2.3) * UI.SwayAngle * 0.25
		if rec.shakeT0 then
			local u = (now - rec.shakeT0) / 0.7
			if u >= 1 then rec.shakeT0 = nil else yaw += math.sin(u * math.pi * 6) * 0.25 * (1 - u) end
		end
		local cf = rec.base * CFrame.Angles(0, yaw, 0) * CFrame.new(0, math.abs(math.sin(t * 1.4)) * 0.04, 0)
		if rec.state == "appear" then
			local u = (now - rec.appearT) / 0.7
			if u >= 1 then rec.state = "idle" ; setAlpha(rec, 1)
			elseif u > 0 then
				setAlpha(rec, smooth(u))
				cf = cf * CFrame.new(0, (1 - smooth(u)) * -1.5, 0)
			else
				setAlpha(rec, 0)
			end
		elseif rec.state == "wait" then
			-- il relève la tête, petit sautillement sur place
			cf = cf * CFrame.new(0, math.abs(math.sin((now - rec.waitT0) * 9)) * 0.35, 0)
			if pending[i] and now - pending[i] > 5 then
				refuseDeer(i)
				task.spawn(fetch)
			end
		end
		rec.model:PivotTo(cf)
		local want = (d <= UI.OutlineDistance and not talking) and 1 or 0
		if rec.state == "wait" then want = 1 end
		rec.outline += (want - rec.outline) * math.min(1, dt * 6)
		rec.hl.OutlineTransparency = 1 - rec.outline * 0.95
		rec.hl.Enabled = rec.outline > 0.01
		rec.prompt.Enabled = rec.state == "idle" and not talking and not (rec.cool and now < rec.cool)
	end
	-- 🛷 les rennes qui s'envolent : petit saut, puis une grande courbe vers le ciel (vers Santa), et pouf d'étoiles
	for k = #flying, 1, -1 do
		local rec = flying[k]
		any = true
		if not rec.model.Parent then table.remove(flying, k) continue end
		local u = math.clamp((now - rec.flyT0) / FLY_T, 0, 1)
		local from = rec.from
		local look = CFrame.lookAt(from.Position, from.Position + rec.dir)
		local hop = math.clamp(u / 0.18, 0, 1)
		local fly = math.clamp((u - 0.15) / 0.85, 0, 1)
		local e = fly * fly
		local pos = from.Position + rec.dir * (e * 55) + Vector3.new(0, math.sin(hop * math.pi) * 2.2 * (1 - fly) + e * 38 + fly * 3, 0)
		local pitch = -math.rad(25) * math.min(1, fly * 3)
		local legs = math.sin(now * 18) * 0.06 * fly          -- il « galope » dans les airs
		rec.model:PivotTo(CFrame.new(pos) * look.Rotation * CFrame.Angles(pitch + legs, 0, 0))
		if rec.mid.Parent then rec.mid.CFrame = rec.model:GetPivot() * CFrame.new(0, rec.size.Y / 2, 0) end
		if u > 0.8 then setAlpha(rec, 1 - (u - 0.8) / 0.2) end
		if u >= 1 then
			FX.Sparkle(pos + Vector3.new(0, rec.size.Y / 2, 0), 24, seq(Color3.new(1, 1, 1), C_GOLD, C_RED), 8)
			rec.model:Destroy()
			table.remove(flying, k)
		end
	end
	return any
end

-- ════════════════════════════════════════════════════════════════
-- 🎉 BANNIÈRES
-- ════════════════════════════════════════════════════════════════
local function uiBurst(parent, n, colors)
	for _ = 1, n do
		local s = math.random(6, 13)
		local f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(s, s),
			BackgroundColor3 = colors[math.random(1, #colors)], BorderSizePixel = 0, Rotation = math.random(0, 90), ZIndex = 40 }, parent)
		corner(f, UDim.new(math.random() < 0.5 and 0.5 or 0.15, 0))
		local a = math.random() * math.pi * 2
		local r = 0.35 + math.random() * 0.45
		tween(f, 0.9 + math.random() * 0.5, { Position = UDim2.fromScale(0.5 + math.cos(a) * r * 0.7, 0.42 + math.sin(a) * r),
			Rotation = f.Rotation + math.random(-200, 200), BackgroundTransparency = 1 }, Enum.EasingStyle.Quart)
		task.delay(1.6, function() f:Destroy() end)
	end
end

local banner
hintBanner = function(line1, line2)
	if banner then banner:Destroy() end
	local vp = workspace.CurrentCamera.ViewportSize
	local k = math.min(1, vp.X / 620)
	local b = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.2), Size = UDim2.fromOffset(520, 96),
		BackgroundTransparency = 1, ZIndex = 45 }, ROOT)
	banner = b
	local sc = new("UIScale", { Scale = 0.3 * k }, b)
	local t1 = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0.58, 0), Text = line1,
		Font = UI.FontTitle, TextScaled = true, TextColor3 = C_GOLD, ZIndex = 46 }, b)
	new("UIStroke", { Color = C_DRED, Thickness = 3.5 }, t1)
	local t2 = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromScale(0, 0.6), Size = UDim2.new(1, 0, 0.36, 0),
		Text = line2, Font = UI.FontTitle, TextScaled = true, TextColor3 = Color3.new(1, 1, 1), ZIndex = 46, TextTransparency = 1 }, b)
	new("UIStroke", { Color = Color3.fromRGB(20, 50, 30), Thickness = 2.5 }, t2)
	tween(sc, 0.5, { Scale = k }, Enum.EasingStyle.Back)
	task.delay(0.3, function() tween(t2, 0.4, { TextTransparency = 0 }) end)
	task.delay(3.2, function()
		if banner ~= b then return end
		tween(sc, 0.3, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		task.delay(0.35, function() b:Destroy() end)
	end)
end

celebrateAll = function(line1, line2)
	if banner then banner:Destroy() end
	FX.Sound("AllFound", nil, 0.7)
	local b = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.24), Size = UDim2.fromOffset(560, 130),
		BackgroundTransparency = 1, ZIndex = 45 }, ROOT)
	banner = b
	local vp = workspace.CurrentCamera.ViewportSize
	local sc = new("UIScale", { Scale = 0.2 * math.min(1, vp.X / 620) }, b)
	local t1 = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0.62, 0), Text = line1,
		Font = UI.FontTitle, TextScaled = true, TextColor3 = C_GOLD, ZIndex = 46 }, b)
	new("UIStroke", { Color = C_DRED, Thickness = 4 }, t1)
	new("UIGradient", { Rotation = 90, Color = seq(Color3.fromRGB(255, 246, 190), C_GOLD) }, t1)
	local t2 = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromScale(0, 0.62), Size = UDim2.new(1, 0, 0.34, 0),
		Text = line2, Font = UI.FontTitle, TextScaled = true, TextColor3 = Color3.new(1, 1, 1),
		ZIndex = 46, TextTransparency = 1 }, b)
	new("UIStroke", { Color = Color3.fromRGB(20, 50, 30), Thickness = 3 }, t2)
	tween(sc, 0.6, { Scale = math.min(1, vp.X / 620) }, Enum.EasingStyle.Back)
	t1.Rotation = -6
	tween(t1, 0.9, { Rotation = 0 }, Enum.EasingStyle.Elastic)
	task.delay(0.35, function() tween(t2, 0.4, { TextTransparency = 0 }) end)
	uiBurst(ROOT, 60, { C_RED, C_GOLD, C_GREEN, C_SNOW })
	local r = hrp()
	if r then FX.Sparkle(r.Position + Vector3.new(0, 2, 0), 40, nil, 8) end
	task.delay(3.6, function()
		if banner ~= b then return end
		tween(sc, 0.35, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		task.delay(0.4, function() b:Destroy() end)
	end)
end

-- 🎄 quête des rennes finie : le sapin reste illuminé (chez toi), même après un respawn ou une nouvelle partie
treeSync = function()
	if not (view and view.TreeLit) then return end
	if inDialog() or FX.IsRunning() then return end
	for _, m in ipairs(santaModels()) do pcall(FX.LightTree, m, view.Tree) end
end

-- ════════════════════════════════════════════════════════════════
-- 🎁 QUÊTE DE LA HOTTE : cadeaux qui brillent autour de Santa, ramassage tout seul en passant dessus,
--    la hotte se remplit (plaque), hotte pleine → « Give Gifts » à côté de Santa
--    (le serveur VÉRIFIE tout, ici ce n'est que de l'affichage)
-- ════════════════════════════════════════════════════════════════
do
	local CU = {
		Grab = 6,                          -- tu passes à moins de … studs d'un cadeau → il saute dans ta hotte
		Scale = 1.35,                      -- taille des cadeaux
		BobHeight = 0.25, BobSpeed = 1.6, SpinSpeed = 1.1,
		LightRange = 9, LightBrightness = 1.3,
		Stars = 4,
		Outline = Color3.fromRGB(255, 226, 110),   -- contour (visible à travers les murs : tu les trouves toujours)
		GiveAction = "Give Gifts", GiveObject = "Santa", GiveHold = 0.25, GiveDistance = 12,
	}
	local COLORS = { C_RED, Color3.fromRGB(46, 160, 80), Color3.fromRGB(70, 130, 240), Color3.fromRGB(240, 190, 50),
		Color3.fromRGB(170, 90, 230), Color3.fromRGB(240, 110, 170) }
	local RIBBONS = { C_GOLD, C_SNOW, C_RED, Color3.fromRGB(46, 160, 80) }
	local playerGui = player:WaitForChild("PlayerGui")
	local cv = nil                  -- vue du serveur (Sack, Need, Count, Total, Full, Items)
	local on = false
	local fresh = false
	local recs = {}
	local pendingId, pendingAt = nil, 0
	local wasFull = false
	local BUSYC = { rise = true, hover = true, dive = true }

	local folder
	local function giftWorld()
		if not folder or not folder.Parent then
			folder = new("Model", { Name = "SantaGifts" }, workspace)
			-- UN seul Highlight pour tous les cadeaux : contour doré visible même derrière un mur
			new("Highlight", { Name = "GiftGlow", Adornee = folder, FillColor = Color3.fromRGB(255, 244, 210), FillTransparency = 0.75,
				OutlineColor = CU.Outline, OutlineTransparency = 0.05, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop }, folder)
		end
		return folder
	end

	local function sackModel()
		local c = player.Character
		return c and c:FindFirstChild("SantaQuestSack")
	end
	local function sackPos()
		local b = sackModel()
		local h = b and (b.PrimaryPart or b:FindFirstChildWhichIsA("BasePart"))
		if h then return h.Position + Vector3.new(0, 0.6, 0) end
		local r = hrp()
		return r and (r.Position + Vector3.new(0, 1, 0)) or nil
	end

	-- ── un cadeau ──
	local function fallbackGift(col, rib)
		local m = new("Model", { Name = "Gift" })
		local box = new("Part", { Name = "Box", Size = Vector3.new(1, 0.9, 1), Color = col, Material = Enum.Material.SmoothPlastic,
			TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth }, m)
		new("Part", { Name = "RibbonA", Size = Vector3.new(1.04, 0.94, 0.2), Color = rib, Material = Enum.Material.SmoothPlastic, CFrame = box.CFrame }, m)
		new("Part", { Name = "RibbonB", Size = Vector3.new(0.2, 0.94, 1.04), Color = rib, Material = Enum.Material.SmoothPlastic, CFrame = box.CFrame }, m)
		new("Part", { Name = "BowL", Shape = Enum.PartType.Ball, Size = Vector3.new(0.34, 0.34, 0.34), Color = rib,
			CFrame = box.CFrame * CFrame.new(-0.16, 0.55, 0) }, m)
		new("Part", { Name = "BowR", Shape = Enum.PartType.Ball, Size = Vector3.new(0.34, 0.34, 0.34), Color = rib,
			CFrame = box.CFrame * CFrame.new(0.16, 0.55, 0) }, m)
		m.PrimaryPart = box
		return m
	end
	local function giftModel(col, scale)
		local kinds = ASSETS and ASSETS:FindFirstChild("Gifts")
		kinds = kinds and kinds:GetChildren() or {}
		local rib = RIBBONS[math.random(1, #RIBBONS)]
		if rib == col then rib = C_GOLD end
		local m = (#kinds > 0) and kinds[math.random(1, #kinds)]:Clone() or fallbackGift(col, rib)
		anchorAll(m)
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") and d:GetAttribute("Tint") then d.Color = col end
		end
		if scale and scale ~= 1 then pcall(function() m:ScaleTo(m:GetScale() * scale) end) end
		return m
	end

	local function setGiftAlpha(rec, a)
		for p, base in pairs(rec.parts) do
			if p.Parent then p.Transparency = base + (1 - base) * (1 - a) end
		end
	end

	local giftStep -- fwd
	local function spawnGift(id, pos, fancy)
		local col = COLORS[math.random(1, #COLORS)]
		local m = giftModel(col, CU.Scale)
		m.Name = "Gift" .. id
		m:PivotTo(CFrame.new(pos))
		m.Parent = giftWorld()
		local pp = m.PrimaryPart
		local rec = { id = id, model = m, pp = pp, home = pos, parts = {}, state = "idle", t = math.random() * 10, col = col }
		local okS, sc = pcall(function() return m:GetScale() end)
		rec.scale0 = okS and sc or 1
		for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then rec.parts[d] = d.Transparency end end
		if pp then
			rec.light = new("PointLight", { Color = col:Lerp(Color3.new(1, 1, 1), 0.35), Range = CU.LightRange,
				Brightness = CU.LightBrightness, Shadows = false }, pp)
			rec.stars = new("ParticleEmitter", { Texture = FX.Tex("Star"), Rate = CU.Stars, LightEmission = 1, LightInfluence = 0,
				Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(0.3, 0.9), SpreadAngle = Vector2.new(180, 180),
				Size = nseq({ 0, 0 }, { 0.4, 0.22 }, { 1, 0 }), Color = seq(Color3.new(1, 1, 1), col), ZOffset = 0.4 },
			new("Attachment", {}, pp))
			pcall(function() rec.stars.Brightness = 2.5 end)
		end
		if fancy then
			rec.state = "appear"
			rec.appearT = os.clock()
			setGiftAlpha(rec, 0)
			FX.Puff(pos, 0.45, true)
		end
		recs[id] = rec
		steppers.gifts = giftStep
		ensureLoop()
		return rec
	end

	local function removeGift(id, puff)
		local rec = recs[id]
		if not rec then return end
		recs[id] = nil
		if puff and rec.pp and rec.pp.Parent then FX.Puff(rec.pp.Position, 0.35) end
		rec.model:Destroy()
	end

	-- ── 🎒 PLAQUE à côté de ta hotte : combien elle est remplie (visible pour toi seulement) ──
	local PANEL_W, PANEL_H, PPS = 2.4, 1.2, 150
	local panelFolder = new("Folder", { Name = "SantaSackPanel" }, workspace)
	local panel = new("Part", { Name = "SackPanel", Size = Vector3.new(PANEL_W, PANEL_H, 0.06), Anchored = true, CanCollide = false,
		CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1 }, nil)
	local faces = {}
	for _, face in ipairs({ Enum.NormalId.Back, Enum.NormalId.Front }) do
		local sg = new("SurfaceGui", { Name = "Panel" .. face.Name, Face = face, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			PixelsPerStud = PPS, LightInfluence = 0, AlwaysOnTop = false, ResetOnSpawn = false }, panel)
		local root = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(110, 14, 26), BorderSizePixel = 0 }, sg)
		corner(root, UDim.new(0, 26))
		new("UIGradient", { Rotation = 90, Color = seq(Color3.fromRGB(196, 36, 48), Color3.fromRGB(110, 14, 26)) }, root)
		new("UIStroke", { Color = Color3.fromRGB(255, 236, 200), Thickness = 7, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, root)
		local sc = new("UIScale", {}, root)
		local title = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(24, 14), Size = UDim2.new(1, -48, 0, 28),
			Text = "🎅 SANTA'S SACK", Font = UI.FontTitle, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = C_GOLD, ZIndex = 2 }, root)
		new("UIStroke", { Color = Color3.fromRGB(50, 4, 10), Thickness = 2 }, title)
		local count = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(24, 44), Size = UDim2.new(1, -48, 0, 70),
			Text = "0 / 30", Font = UI.FontTitle, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = Color3.new(1, 1, 1), ZIndex = 2 }, root)
		new("UIStroke", { Color = Color3.fromRGB(50, 4, 10), Thickness = 3 }, count)
		local track = new("Frame", { Position = UDim2.fromOffset(24, 122), Size = UDim2.new(1, -48, 0, 14), BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromRGB(50, 4, 10), ZIndex = 2 }, root)
		corner(track, UDim.new(0.5, 0))
		local bar = new("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3 }, track)
		corner(bar, UDim.new(0.5, 0))
		local barGrad = new("UIGradient", { Rotation = 90, Color = seq(Color3.fromRGB(255, 246, 190), C_GOLD) }, bar)
		local sub = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(24, 142), Size = UDim2.new(1, -48, 0, 26),
			Text = "", Font = UI.FontTitle, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = Color3.fromRGB(255, 220, 220), ZIndex = 2 }, root)
		new("UIStroke", { Color = Color3.fromRGB(50, 4, 10), Thickness = 2 }, sub)
		table.insert(faces, { count = count, bar = bar, barGrad = barGrad, sub = sub, scale = sc })
	end
	local panelOffset = nil

	-- ── 🎅 repère au-dessus de Santa quand ta hotte est pleine ──
	local mk = new("BillboardGui", { Name = "SantaGiftMarker", Size = UDim2.fromOffset(240, 92), StudsOffset = Vector3.new(0, 3.6, 0),
		AlwaysOnTop = true, LightInfluence = 0, ResetOnSpawn = false, Enabled = false }, playerGui)
	local mkText = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34), Text = "Bring the presents here!",
		Font = UI.FontTitle, TextScaled = true, TextColor3 = C_GOLD }, mk)
	new("UIStroke", { Color = C_DRED, Thickness = 2.5 }, mkText)
	local mkArrow = new("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 34),
		Size = UDim2.fromOffset(60, 54), Text = "▼", Font = UI.FontTitle, TextScaled = true, TextColor3 = C_RED }, mk)
	new("UIStroke", { Color = Color3.fromRGB(60, 6, 12), Thickness = 3 }, mkArrow)

	-- ── ✋ « Give Gifts » : un prompt à toi, posé sur Santa (son « Talk » est éteint pendant ce temps) ──
	local giveFolder = new("Folder", { Name = "SantaGiftGive" }, workspace)
	local givePart = new("Part", { Name = "GiveGifts", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
		Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2) }, giveFolder)
	local givePrompt = new("ProximityPrompt", { Name = "GiveGifts", ActionText = CU.GiveAction, ObjectText = CU.GiveObject,
		HoldDuration = CU.GiveHold, MaxActivationDistance = CU.GiveDistance, RequiresLineOfSight = false,
		KeyboardKeyCode = Enum.KeyCode.E, Enabled = false }, givePart)
	local giving = 0
	local talkOff = {}
	local function santaTalk(off)
		if off then
			for _, m in ipairs(santaModels()) do
				for _, d in ipairs(m:GetDescendants()) do
					if d:IsA("ProximityPrompt") and talkOff[d] == nil then
						talkOff[d] = d.Enabled
						d.Enabled = false
					end
				end
			end
		else
			for d, was in pairs(talkOff) do if d.Parent then d.Enabled = was end end
			table.clear(talkOff)
		end
	end

	-- ── 🎒 Santa t'a prêté sa hotte : il ne l'a plus sur lui (chez toi seulement) ──
	local hiddenBag = false
	local function hideSantaBags(hide)
		if not hide and not hiddenBag then return end
		hiddenBag = hide
		for _, m in ipairs(santaModels()) do
			local bag = m:FindFirstChild("SantaBag")
			if bag then
				if bag:IsA("BasePart") then bag.LocalTransparencyModifier = hide and 1 or 0 end
				for _, d in ipairs(bag:GetDescendants()) do
					if d:IsA("BasePart") then d.LocalTransparencyModifier = hide and 1 or 0 end
				end
			end
		end
	end

	local function updateHud()
		local full = on and cv and cv.Full == true
		local need = cv and math.max(cv.Need or 0, 1) or 1
		local n = cv and math.min(cv.Sack or 0, need) or 0
		for _, f in ipairs(faces) do
			f.count.Text = full and "FULL" or ("%d / %d"):format(n, need)
			f.count.TextColor3 = full and Color3.fromRGB(170, 255, 170) or Color3.new(1, 1, 1)
			tween(f.bar, 0.25, { Size = UDim2.fromScale(full and 1 or math.clamp(n / need, 0, 1), 1) })
			f.barGrad.Color = full and seq(Color3.fromRGB(200, 255, 190), C_GREEN) or seq(Color3.fromRGB(255, 246, 190), C_GOLD)
			f.sub.Text = full and "Bring it back to Santa!" or ("Santa has %d / %d presents"):format(cv and cv.Count or 0, cv and cv.Total or 0)
		end
		givePrompt.Enabled = full and os.clock() > giving
		santaTalk(full)
	end

	local function grab(rec)
		local now = os.clock()
		pendingId, pendingAt = rec.id, now
		actionRE:FireServer("gift", rec.id)
		rec.state = "rise"
		rec.riseT0 = now
		rec.riseFrom = rec.model:GetPivot()
		FX.Sound("Pop", rec.pp, 0.35)
		if rec.stars then rec.stars.Rate = CU.Stars * 4 end
	end
	local function backGift(rec)
		if not rec or rec.state == "dive" then return end
		rec.state = "back"
		rec.backT0 = os.clock()
		rec.backFrom = rec.model:GetPivot()
		rec.cool = os.clock() + 1.5
		setGiftAlpha(rec, 1)
		if rec.stars then rec.stars.Rate = CU.Stars end
	end

	local function giftBurst(rec, target)
		FX.Sparkle(target, 14, seq(Color3.new(1, 1, 1), rec.col, C_GOLD), 5)
		FX.Sound("PageGet", nil, 0.45)
		local b = sackModel()
		if b then
			local h = new("Highlight", { Name = "SackGlow", Adornee = b, FillColor = rec.col, FillTransparency = 0.4,
				OutlineColor = Color3.new(1, 1, 1), OutlineTransparency = 0.1, DepthMode = Enum.HighlightDepthMode.Occluded }, b)
			tween(h, 0.6, { FillTransparency = 1, OutlineTransparency = 1 })
			task.delay(0.7, function() h:Destroy() end)
		end
		for _, f in ipairs(faces) do
			f.scale.Scale = 1.08
			tween(f.scale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end

	-- 🎁→🎅 les cadeaux de ta hotte volent vers Santa
	local function deliverFx(amount)
		local from = sackPos()
		local sm = nearestSantaModel()
		local root = sm and sm:FindFirstChild("HumanoidRootPart")
		if not (from and root) then return end
		local to = root.Position + Vector3.new(0, 1.2, 0)
		local n = math.clamp(amount or 5, 3, 12)
		for k = 1, n do
			task.delay((k - 1) * 0.07, function()
				local col = COLORS[math.random(1, #COLORS)]
				local m = giftModel(col, 0.8)
				m.Parent = giftWorld()
				local t0 = os.clock()
				local side = (math.random() - 0.5) * 3
				local conn
				conn = RunService.Heartbeat:Connect(function()
					local u = math.clamp((os.clock() - t0) / 0.6, 0, 1)
					local mid = from:Lerp(to, 0.5) + Vector3.new(side, 4, 0)
					local q = 1 - u
					local p = from * (q * q) + mid * (2 * q * u) + to * (u * u)
					m:PivotTo(CFrame.new(p) * CFrame.Angles(u * 9, u * 7, 0))
					if u >= 1 then
						conn:Disconnect()
						m:Destroy()
						if k % 3 == 0 or k == n then FX.Sparkle(to, 8, seq(Color3.new(1, 1, 1), col), 4) end
					end
				end)
			end)
		end
		task.delay(n * 0.07 + 0.6, function()
			FX.Burst(to, 0.6, { C_GOLD, C_RED })
			FX.Sound("Jingle", nil, 0.5)
		end)
	end

	local function sync(c)
		cv = c
		local want = {}
		if c and c.Items and not (fresh and inDialog()) then
			for _, it in ipairs(c.Items) do
				if type(it.P) == "table" then want[it.Id] = Vector3.new(it.P[1], it.P[2], it.P[3]) end
			end
		end
		for id, rec in pairs(recs) do
			if not want[id] and not BUSYC[rec.state] then removeGift(id, c ~= nil and c.Full == true) end
		end
		local spawned = 0
		for id, pos in pairs(want) do
			if not recs[id] and pendingId ~= id then spawnGift(id, pos, true) ; spawned += 1 end
		end
		if fresh and spawned > 0 then
			fresh = false
			task.delay(0.4, function() hintBanner("Fill Santa's sack!", "Grab the glowing presents around him 🎁") end)
		end
		local full = c ~= nil and c.Full == true
		if full and not wasFull and not fresh then
			FX.Sound("AllFound", nil, 0.5)
			hintBanner("Your sack is full!", "Bring it back to Santa 🎅")
		end
		wasFull = full
		updateHud()
		steppers.gifts = giftStep
		ensureLoop()
	end

	giftHook.view = function(v)
		local a = v and v.active
		local c = (a and a.Goal and a.Goal.Type == "gifts") and a.Gifts or nil
		on = c ~= nil
		if not on then
			for id in pairs(recs) do removeGift(id, false) end
			pendingId = nil
			cv = nil
			wasFull = false
			givePrompt.Enabled = false
			mk.Enabled = false
			if panel.Parent then panel.Parent = nil ; panelOffset = nil end
			santaTalk(false)
			hideSantaBags(false)
			return
		end
		hideSantaBags(true)
		sync(c)
	end
	giftHook.accepted = function() fresh = true end
	giftHook.toast = function(p)
		if p.GiftGot then
			local rec = recs[p.GiftGot]
			if pendingId == p.GiftGot then pendingId = nil end
			if rec then
				rec.confirmed = true
				if rec.state == "idle" or rec.state == "back" or rec.state == "appear" then
					rec.state = "hover"
					rec.riseFrom = rec.model:GetPivot()
				end
			end
		elseif p.GiftRefused then
			if pendingId == p.GiftRefused then pendingId = nil end
			backGift(recs[p.GiftRefused])
			if p.SackFull then hintBanner("Your sack is full!", "Bring it back to Santa 🎅") end
		end
		if p.GiftGive then
			giving = 0
			deliverFx(p.GiftGive)
			local c = p.Gifts or {}
			task.delay(0.9, function()
				if p.AllGifts then
					celebrateAll("ALL PRESENTS DELIVERED!", "Santa is so happy! 🎅")
				else
					hintBanner(("%d / %d presents!"):format(c.Count or 0, c.Total or 0), "Go get more presents! 🎁")
				end
			end)
		end
		if p.Gifts and on then sync(p.Gifts) end
	end

	givePrompt.Triggered:Connect(function()
		if not (on and cv and cv.Full) or inDialog() or os.clock() < giving then return end
		giving = os.clock() + 4
		givePrompt.Enabled = false
		actionRE:FireServer("give")
	end)

	local RISE_C, DIVE_C = 0.35, 0.4
	local nextHide = 0
	giftStep = function(dt, now)
		local talking = inDialog()
		local r = hrp()
		local me = r and r.Position
		local full = on and cv and cv.Full == true
		local b = sackModel()
		local h = b and (b.PrimaryPart or b:FindFirstChildWhichIsA("BasePart"))
		-- 🎒 la plaque suit ta hotte, à sa droite, tournée comme ton perso (lisible derrière toi et devant)
		local showPanel = on and h ~= nil and r ~= nil and not talking
		if showPanel then
			if not panelOffset then
				local okE, ext = pcall(function() return b:GetExtentsSize() end)
				local wdt = (okE and ext and ext.X > 0.2 and ext.X < 8) and ext.X or 1.8
				panelOffset = CFrame.new(wdt / 2 + PANEL_W / 2 + 0.3, 0.2, 0)
			end
			panel.CFrame = CFrame.new(h.Position) * r.CFrame.Rotation * panelOffset
			if panel.Parent ~= panelFolder then panel.Parent = panelFolder end
		elseif panel.Parent then
			panel.Parent = nil
			panelOffset = nil
		end
		-- 1 fois par seconde : le sac de Santa reste caché chez toi (une animation peut le remontrer)
		if on and now > nextHide then nextHide = now + 1 ; hideSantaBags(true) end
		local sm = (on and (full or giving > now)) and nearestSantaModel() or nil
		local sroot = sm and sm:FindFirstChild("HumanoidRootPart")
		local head = sm and (sm:FindFirstChild("Head") or sroot)
		if head and mk.Adornee ~= head then mk.Adornee = head end
		mk.Enabled = (full and head ~= nil and not talking) == true
		if mk.Enabled then mkArrow.Position = UDim2.new(0.5, 0, 0, 34 + math.abs(math.sin(now * 4)) * 8) end
		if sroot then givePart.CFrame = sroot.CFrame end
		if full and not givePrompt.Enabled and now > giving and not talking then givePrompt.Enabled = true end
		if full then for _, f in ipairs(faces) do f.scale.Scale = 1 + math.abs(math.sin(now * 3)) * 0.04 end end
		local any = false
		for id, rec in pairs(recs) do
			if not rec.model.Parent then recs[id] = nil continue end
			any = true
			rec.t += dt
			local t = rec.t
			if rec.state == "idle" or rec.state == "appear" then
				local cf = CFrame.new(rec.home + Vector3.new(0, math.sin(t * CU.BobSpeed) * CU.BobHeight, 0))
					* CFrame.Angles(0, t * CU.SpinSpeed, math.sin(t * 0.9) * 0.18)
				if rec.state == "appear" then
					local u = (now - rec.appearT) / 0.6
					if u >= 1 then rec.state = "idle" ; setGiftAlpha(rec, 1)
					else
						setGiftAlpha(rec, smooth(u))
						cf = cf * CFrame.new(0, (1 - smooth(u)) * -1, 0)
					end
				end
				rec.model:PivotTo(cf)
				if rec.state == "idle" and me and not talking and not full and not pendingId
					and not (rec.cool and now < rec.cool) and (me - rec.home).Magnitude <= CU.Grab then
					grab(rec)
				end
			elseif rec.state == "rise" or rec.state == "hover" then
				local u = rec.state == "rise" and math.clamp((now - rec.riseT0) / RISE_C, 0, 1) or 1
				local e = 1 - (1 - u) ^ 3
				local pos = rec.riseFrom.Position + Vector3.new(0, 1.6 * e, 0)
				rec.spin = (rec.spin or 0) + dt * (2 + e * 8)
				rec.model:PivotTo(CFrame.new(pos) * CFrame.Angles(0, rec.spin, 0))
				if u >= 1 then rec.state = "hover" end
				if rec.state == "hover" and rec.confirmed then
					rec.state = "dive"
					rec.diveT0 = now
					rec.diveFrom = rec.model:GetPivot()
				elseif pendingId == id and now - pendingAt > 5 then
					pendingId = nil
					backGift(rec)
					task.spawn(fetch)
				end
			elseif rec.state == "dive" then
				-- ⬇️ il plonge dans ta hotte en tournoyant, rapetisse… et éclate
				local u = math.clamp((now - rec.diveT0) / DIVE_C, 0, 1)
				local e = u * u * u
				local target = sackPos() or rec.home
				local from = rec.diveFrom.Position
				local mid = from:Lerp(target, 0.4) + Vector3.new(0, 1, 0)
				local q = 1 - e
				local pos = from * (q * q) + mid * (2 * q * e) + target * (e * e)
				rec.spin = (rec.spin or 0) + dt * 14
				rec.model:PivotTo(CFrame.new(pos) * CFrame.Angles(0, rec.spin, 0))
				pcall(function() rec.model:ScaleTo(rec.scale0 * math.max(0.15, 1 - e * 0.85)) end)
				if u >= 1 then
					giftBurst(rec, target)
					recs[id] = nil
					rec.model:Destroy()
				end
			elseif rec.state == "back" then
				local u = math.clamp((now - rec.backT0) / 0.6, 0, 1)
				rec.model:PivotTo(rec.backFrom:Lerp(CFrame.new(rec.home), 1 - (1 - u) ^ 3))
				if u >= 1 then rec.state = "idle" end
			end
		end
		return on or any
	end
end

-- ════════════════════════════════════════════════════════════════
-- 📨 MESSAGES DU SERVEUR
-- ════════════════════════════════════════════════════════════════
toastRE.OnClientEvent:Connect(function(p)
	if type(p) ~= "table" then return end
	if p.Deer then
		local i = p.Deer
		if deer[i] then launchDeer(i, p)
		else
			pending[i] = nil
			if p.AllFound then task.delay(0.3, function() celebrateAll("ALL REINDEER FOUND!", "Go tell Santa 🎅") end) end
		end
		if deerQuest and deerQuest.Reindeer and deerQuest.Reindeer[i] then
			local rd = deerQuest.Reindeer[i]
			rd.Got, rd.Name, rd.Icon, rd.P = true, p.Name, p.Icon, nil
		end
		task.delay(2.5, fetch)
	elseif p.DeerRefused then
		refuseDeer(p.DeerRefused)
	elseif p.Gifts or p.GiftRefused or p.GiftGot or p.GiftGive then
		if giftHook.toast then giftHook.toast(p) end
	elseif p.Refresh then
		if p.Accepted then
			freshPending = true
			if giftHook.accepted then giftHook.accepted() end
		end
		task.spawn(fetch)
	elseif p.StepId then
		task.delay(0.5, fetch)
	end
end)

-- la fin d'une discussion : on remet tout d'aplomb (rennes, cadeaux, sapin)
player:GetAttributeChangedSignal("InNpcDialog"):Connect(function()
	if not inDialog() then task.delay(0.6, fetch) end
end)

task.delay(2, fetch)
