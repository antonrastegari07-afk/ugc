--[[
	✨ HammerFX — effets du Shockwave Hammer (LOCAL : chaque joueur les crée chez lui, rien n'est répliqué)
	📍 ReplicatedStorage ▸ HammerFX   (ModuleScript, placé par l'installeur Noel178)

	  • TRAÎNÉES sur la masse (longues et larges) pendant la sortie, le tour, le salto et le vol
	  • LIGNES DE VITESSE discrètes (bouts des bras / des pieds + traits autour du corps) pendant le salto et le vol
	  • IMPACT au rebond : flash, bulle de choc, 2 ondes au sol, traits qui jaillissent, éclats, étincelles, poussière
	    + REBOND : anneaux d'air qui montent sous les pieds et traits vers le haut
	    (en plein vol : même onde de choc, sans la poussière du sol)
	  • ÉTINCELLES de temps en temps quand la masse racle le sol en marchant
	  • RECHARGÉ : éclat sur la masse + petite aura tant que le rebond est prêt
	  • MÉDAILLON numéroté en vrai pendule (même simulation que la faux)
	  • marteau DORÉ : éclats qui scintillent au hasard + traînée d'étincelles dorées quand il bouge
	  • BASSE PERFORMANCE : moins d'effets automatiquement (images par seconde basses, graphismes bas,
	    particules coupées dans les Settings, mobile)
	Textures : celles de la faux (SCYTHE_CONFIG ▸ Textures) sauf si HAMMER_CONFIG ▸ Textures en donne une autre.
	Aucune boucle permanente : la mise à jour par image ne tourne QUE quand au moins un marteau est en main.
--]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local Players           = game:GetService("Players")
local TweenService      = game:GetService("TweenService")
local Debris            = game:GetService("Debris")

local Config = require(ReplicatedStorage:WaitForChild("HAMMER_CONFIG"))
local FX = {}

local E = Config.Effects or {}
local G = Config.Glow or {}
local LE = Config.LowEnd or {}
local function opt(name) return E[name] ~= false end
local function num(t, k, d) local v = t and t[k] ; return type(v) == "number" and v or d end
local rnd = Random.new()

-- ════════════════════════════════════════════════════════════════
-- 📉 QUALITÉ : 1 = tout, 0.5 = appareil modeste / images basses, 0.25 = très bas
-- ════════════════════════════════════════════════════════════════
local MOBILE = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local Q = { scale = 1, fps = 60, lowSince = nil, okSince = nil, fpsK = 1, nextCheck = 0 }
local function settingsK()
	local lp = Players.LocalPlayer
	local k = MOBILE and num(LE, "ParticleScale", 0.5) or 1
	if lp then
		if lp:GetAttribute("SettingPerfParticles") == false then k = math.min(k, 0.3) end
		local q = tonumber(lp:GetAttribute("SettingPerfQuality"))
		if q and q > 0 and q <= 30 then k = math.min(k, 0.5) end
	end
	pcall(function()
		local s = UserSettings():GetService("UserGameSettings").SavedQualityLevel
		local n = tonumber(tostring(s):match("QualityLevel(%d+)"))
		if n and n <= 3 then k = math.min(k, 0.5) end
	end)
	return k
end
Q.setK = settingsK()
local function refreshScale() Q.scale = math.min(Q.setK, Q.fpsK) end
refreshScale()
-- appelée à chaque image quand un marteau est en main : moyenne des FPS, baisse / remonte avec un peu d'hystérésis
local function measure(dt, now)
	if dt > 0 then Q.fps += (1 / dt - Q.fps) * math.min(1, dt * 1.5) end
	if now < Q.nextCheck then return end
	Q.nextCheck = now + 0.5
	Q.setK = settingsK()
	local minF, veryF = num(LE, "MinFPS", 40), num(LE, "VeryLowFPS", 25)
	local want = (Q.fps < veryF and 0.25) or (Q.fps < minF and 0.5) or 1
	if want < Q.fpsK then
		Q.lowSince = Q.lowSince or now
		if now - Q.lowSince > 1.5 then Q.fpsK = want ; Q.lowSince = nil end
	elseif want > Q.fpsK then
		Q.okSince = Q.okSince or now
		if now - Q.okSince > 6 then Q.fpsK = math.min(1, Q.fpsK * 2) ; Q.okSince = nil end
	else
		Q.lowSince, Q.okSince = nil, nil
	end
	refreshScale()
end
function FX.Quality() return Q.scale end

-- textures de la faux (déjà uploadées) : on les reprend
local SCY = {}
pcall(function()
	local f = ReplicatedStorage:FindFirstChild("JackScythe")
	local m = f and f:FindFirstChild("SCYTHE_CONFIG")
	if m then SCY = (require(m).Textures or {}) end
end)
local BUILTIN = {
	Glow = "rbxasset://textures/particles/forcefield_glow_main.dds",
	Spark = "rbxasset://textures/particles/sparkles_main.dds",
	Star = "rbxasset://textures/particles/sparkles_main.dds",
	Ring = "rbxasset://textures/particles/explosion01_shockwave_main.dds",
	Smoke4x4 = "rbxasset://textures/particles/smoke_main.dds",
	Slash = "rbxasset://textures/particles/forcefield_glow_main.dds",
	Shard = "rbxasset://textures/particles/sparkles_main.dds",
	-- [v178] impact et rechargement (si vide dans HAMMER_CONFIG)
	Crescent = "rbxasset://textures/particles/forcefield_glow_main.dds",
	SurfaceWave = "rbxasset://textures/particles/explosion01_shockwave_main.dds",
	ScatterWave = "rbxasset://textures/particles/explosion01_shockwave_main.dds",
	Streak = "rbxasset://textures/particles/forcefield_glow_main.dds",
	Rays = "rbxasset://textures/particles/forcefield_glow_main.dds",
	Sparkle = "rbxasset://textures/particles/sparkles_main.dds",
	SoftRing = "rbxasset://textures/particles/explosion01_shockwave_main.dds",
}
local function idOf(v)
	if type(v) == "number" then v = tostring(v) end
	if type(v) == "string" and v ~= "" then return v:find("rbx") and v or ("rbxassetid://" .. v) end
	return nil
end
local function custom(name) return idOf((Config.Textures or {})[name]) or idOf(SCY[name]) end
local function TEX(name)
	if name == "Snow" then return custom("Snow") or TEX("Star") end
	return custom(name) or BUILTIN[name] or ""
end

-- planches (flipbooks) : seulement quand la texture vient d'un ID (les textures intégrées de Roblox n'en ont pas)
local FLIP = { Smoke4x4 = "Grid4x4", Crescent = "Grid8x8", SurfaceWave = "Grid4x4", Sparkle = "Grid8x8" }
local function flip(e, name, mode)
	local lay = FLIP[name]
	if not lay or not custom(name) then return end
	pcall(function()
		e.FlipbookLayout = Enum.ParticleFlipbookLayout[lay]
		e.FlipbookMode = Enum.ParticleFlipbookMode[mode or "OneShot"]
	end)
end

local function palette(gold)
	local key = gold and "Gold" or "Normal"
	return (Config.Colors and Config.Colors[key]) or {}
end
local WHITE = Color3.new(1, 1, 1)

-- ── outils ──────────────────────────────────────────────────────
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function setp(o, k, v) pcall(function() o[k] = v end) end
local function seq(...)
	local cs = { ... }
	if #cs == 1 then return ColorSequence.new(cs[1]) end
	local kp = {}
	for i, c in ipairs(cs) do table.insert(kp, ColorSequenceKeypoint.new((i - 1) / (#cs - 1), c)) end
	return ColorSequence.new(kp)
end
local function nseq(...)
	local kp = {}
	for _, p in ipairs({ ... }) do table.insert(kp, NumberSequenceKeypoint.new(p[1], p[2], p[3] or 0)) end
	return NumberSequence.new(kp)
end
-- n particules × qualité (rien si ça arrondit à 0)
local function emit(e, n, mul)
	local k = math.floor(n * Q.scale * (mul or 1) + 0.5)
	if k >= 1 then e:Emit(k) end
end

local fxFolder
local function folder()
	if fxFolder and fxFolder.Parent then return fxFolder end
	fxFolder = workspace:FindFirstChild("HammerFX_Local") or new("Folder", { Name = "HammerFX_Local" }, workspace)
	return fxFolder
end
local function anchorAt(cf, life)
	local p = new("Part", { Name = "FX_Anchor", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
		Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = cf, CastShadow = false }, folder())
	Debris:AddItem(p, life or 3)
	return p
end

local SOUND_DEF = { Equip = "rbxasset://sounds/unsheath.wav", Swing = "rbxasset://sounds/swordslash.wav",
	Slam = "rbxasset://sounds/collide.wav", Ready = "rbxasset://sounds/electronicpingshort.wav" }
local function sfx(name, parent, volMul)
	local s = (Config.Sounds or {})[name] or {}
	local id = idOf(s.Id) or SOUND_DEF[name]
	if not id then return nil end
	local snd = new("Sound", { Name = "FX_" .. name, SoundId = id, Volume = (s.Volume or 0.5) * (volMul or 1),
		RollOffMaxDistance = 90 }, parent)
	snd:Play()
	Debris:AddItem(snd, 4)
	return snd
end
FX.Sound = sfx

-- son en boucle (la masse qui racle le sol en courant) : nil si aucun Id dans la config
function FX.Loop(name, parent)
	local s = (Config.Sounds or {})[name] or {}
	local id = idOf(s.Id)
	if not id or not parent then return nil end
	return new("Sound", { Name = "FX_" .. name, SoundId = id, Volume = s.Volume or 0.3, Looped = true,
		RollOffMaxDistance = 60 }, parent)
end

-- ════════════════════════════════════════════════════════════════
-- 🔩 moteur du médaillon : Transform posé à chaque image (après l'Animator, avant la physique)
-- ════════════════════════════════════════════════════════════════
local lastT = setmetatable({}, { __mode = "k" })
local function driveMotor(m, T)
	if not m or not m.Part1 then return end
	lastT[m] = T
	setp(m, "Transform", T)
end

local handles = {}     -- [tool] = h
local stepConn, simConn

local function stopLoopIfIdle()
	if next(handles) == nil then
		if stepConn then stepConn:Disconnect() ; stepConn = nil end
		if simConn then simConn:Disconnect() ; simConn = nil end
	end
end

local function startLoop()
	if stepConn then return end
	local okP, ev = pcall(function() return RunService.PreSimulation end)
	if not okP or not ev then pcall(function() ev = RunService.Stepped end) end
	simConn = ev and ev:Connect(function()
		for m, T in pairs(lastT) do
			if m.Parent and m.Part1 then setp(m, "Transform", T) end
		end
	end)
	stepConn = RunService.RenderStepped:Connect(function(dt)
		local now = os.clock()
		measure(dt, now)
		dt = math.min(dt, 1 / 20)
		for tool, h in pairs(handles) do
			if not tool.Parent then FX.Detach(tool)
			else
				local ok, err = pcall(h.step, h, dt, now)
				if not ok and Config.Debug then warn("[HammerFX]", err) end
			end
		end
		stopLoopIfIdle()
	end)
end

-- raycast au sol (sans les persos ni les effets)
local rayP = RaycastParams.new()
rayP.FilterType = Enum.RaycastFilterType.Exclude
rayP.RespectCanCollide = true
local function groundBelow(from, len, char)
	rayP.FilterDescendantsInstances = { char, folder() }
	return workspace:Raycast(from, Vector3.new(0, -len, 0), rayP)
end

-- ════════════════════════════════════════════════════════════════
-- 🧷 POSE DES EFFETS SUR UN MARTEAU
-- ════════════════════════════════════════════════════════════════
function FX.Get(tool) return handles[tool] end

function FX.Attach(tool, isLocal)
	if handles[tool] then return handles[tool] end
	local handle = tool:FindFirstChild("Handle")
	if not handle then return nil end
	local gold = tool:GetAttribute("Gold") == true
	local P = palette(gold)
	local made = {}
	local function keep(o) table.insert(made, o) return o end
	local char = tool.Parent
	local h = { tool = tool, gold = gold, P = P, isLocal = isLocal, made = made,
		trailUntil = -99, linesUntil = -99, flyUntil = -99, nextSpark = os.clock() + 1, nextTwinkle = 0, ready = true }
	local center = handle:FindFirstChild("HeadCenter")
	h.center = center

	-- 💡 lueur de la masse (fixe : la changer à chaque image ferait clignoter la texture)
	local sa = handle:FindFirstChildOfClass("SurfaceAppearance")
	if sa then pcall(function() sa.EmissiveStrength = math.max(0, num(G, "Head", 2)) end) end

	-- 🏷️ numéro du médaillon
	for _, d in ipairs(tool:GetDescendants()) do
		if d:IsA("SurfaceGui") and d.Name == "PlaqueGui" then
			setp(d, "LightInfluence", 0)
			setp(d, "Brightness", num(G, "NumberBrightness", 2.2))
			local n, s = d:FindFirstChild("Serial"), d:FindFirstChild("SerialShine")
			if n and P.Number then n.TextColor3 = P.Number end
			if s and P.NumberGlow then s.TextColor3 = P.NumberGlow end
			for _, st in ipairs(s and s:GetChildren() or {}) do
				if st:IsA("UIStroke") and P.NumberGlow then st.Color = P.NumberGlow end
			end
		end
	end

	-- 🌠 traînées de la masse : 2 rubans (un à chaque bout de la masse), plus larges que la masse, longs
	h.trails = {}
	if opt("HeadTrails") then
		local life = num(E, "TrailLifetime", 0.5)
		local wide = num(E, "TrailWidth", 1.35)
		local pairs_ = { { "TrailA1", "TrailA2" }, { "TrailB1", "TrailB2" } }
		for i, pr in ipairs(pairs_) do
			local a0, a1 = handle:FindFirstChild(pr[1]), handle:FindFirstChild(pr[2])
			if a0 and a1 then
				local mid = (a0.Position + a1.Position) / 2
				local half = (a1.Position - a0.Position) / 2 * wide
				local b0 = keep(new("Attachment", { Name = "FX_Trail" .. i .. "a", Position = mid - half }, handle))
				local b1 = keep(new("Attachment", { Name = "FX_Trail" .. i .. "b", Position = mid + half }, handle))
				local col = gold and seq(P.Core, P.Gold, P.Red) or (i == 1 and seq(P.Core, P.Red, P.Gold) or seq(P.Core, P.Green, P.Gold))
				local tr = keep(new("Trail", { Name = "FX_HeadTrail" .. i, Attachment0 = b0, Attachment1 = b1, Texture = TEX("Slash"),
					Lifetime = life, LightEmission = 0.9, LightInfluence = 0, FaceCamera = false, MinLength = 0.05,
					Color = col, Transparency = nseq({ 0, 0.12 }, { 0.45, 0.5 }, { 1, 1 }), WidthScale = nseq({ 0, 1 }, { 1, 0.35 }),
					Enabled = false }, handle))
				setp(tr, "Brightness", gold and 3 or 2.2)
				table.insert(h.trails, tr)
			end
		end
	end

	-- 💨 lignes de vitesse : fines traînées au bout des mains et des pieds + traits autour du corps
	h.lines, h.streaks = {}, {}
	if opt("SpeedLines") and char and char:FindFirstChildOfClass("Humanoid") then
		local limbs = { { "Right Arm", "RightHand" }, { "Left Arm", "LeftHand" }, { "Right Leg", "RightFoot" }, { "Left Leg", "LeftFoot" } }
		for _, l in ipairs(limbs) do
			local part = char:FindFirstChild(l[1]) or char:FindFirstChild(l[2])
			if part and part:IsA("BasePart") then
				local y = part.Size.Y / 2
				local a0 = keep(new("Attachment", { Name = "FX_Line0", Position = Vector3.new(0, -y + 0.05, 0) }, part))
				local a1 = keep(new("Attachment", { Name = "FX_Line1", Position = Vector3.new(0, -y + 0.2, 0) }, part))
				local t = keep(new("Trail", { Name = "FX_SpeedLine", Attachment0 = a0, Attachment1 = a1, Texture = TEX("Glow"),
					Lifetime = 0.14, LightEmission = 0.5, LightInfluence = 0, FaceCamera = true, MinLength = 0.05,
					Color = seq(WHITE, P.Core or WHITE), Transparency = nseq({ 0, 0.5 }, { 1, 1 }), WidthScale = nseq({ 0, 1 }, { 1, 0 }),
					Enabled = false }, part))
				table.insert(h.lines, t)
			end
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp then
			for _, off in ipairs({ Vector3.new(1.7, 0.6, 0.4), Vector3.new(-1.7, 0.2, 0.4), Vector3.new(0.3, 2.4, 0.6) }) do
				local a = keep(new("Attachment", { Name = "FX_Streak", Position = off }, hrp))
				local e = keep(new("ParticleEmitter", { Name = "FX_Streak", Texture = TEX("Glow"), Rate = 0, Enabled = true,
					Lifetime = NumberRange.new(0.1, 0.16), Speed = NumberRange.new(26, 36), SpreadAngle = Vector2.new(6, 6),
					EmissionDirection = Enum.NormalId.Back, Orientation = Enum.ParticleOrientation.VelocityParallel,
					Size = nseq({ 0, 0.22 }, { 1, 0.1 }), Transparency = nseq({ 0, 0.6 }, { 1, 1 }), Color = seq(WHITE),
					LightEmission = 0.4, LightInfluence = 0 }, a))
				setp(e, "Squash", nseq({ 0, 2.6 }, { 1, 2.6 }))
				table.insert(h.streaks, e)
			end
		end
	end

	-- ⭐ éclats qui scintillent sur l'or de la masse (centre + 4 coins) : doré = beaucoup et au hasard, normal = un peu
	h.glints, h.glintBase = {}, 0
	local glintOn = gold and opt("GoldStars") or (not gold and opt("NormalGlints"))
	if glintOn then
		h.glintBase = gold and num(E, "GoldGlintRate", 3) * num(E, "GoldSparkle", 1.6) or num(E, "NormalGlintRate", 1.2)
		for _, nm in ipairs({ "HeadCenter", "TrailA1", "TrailA2", "TrailB1", "TrailB2" }) do
			local at = handle:FindFirstChild(nm)
			if at and h.glintBase > 0 then
				local big = gold and 0.95 or 0.55
				local g = keep(new("ParticleEmitter", { Name = "FX_GoldGlint", Texture = TEX("Star"), Rate = h.glintBase * Q.scale,
					Lifetime = NumberRange.new(0.2, 0.55), Speed = NumberRange.new(0.4, 1.8), Drag = 6,
					SpreadAngle = Vector2.new(180, 180), Size = nseq({ 0, 0 }, { 0.3, big * 0.75, big * 0.45 }, { 1, 0 }),
					Color = seq(P.Core, P.Gold), LightEmission = 1, LightInfluence = 0, Rotation = NumberRange.new(0, 360),
					RotSpeed = NumberRange.new(-160, 160), ZOffset = 0.6 }, at))
				setp(g, "Brightness", gold and 4 or 2.5)
				table.insert(h.glints, g)
			end
		end
	end
	-- ✨ marteau DORÉ : traînée d'étincelles qui restent un peu en l'air derrière la masse quand elle bouge
	if gold and opt("GoldTrail") and center then
		h.goldTrail = keep(new("ParticleEmitter", { Name = "FX_GoldTrail", Texture = TEX("Star"), Rate = 0,
			Lifetime = NumberRange.new(0.45, 1.0), Speed = NumberRange.new(0.3, 1.6), SpreadAngle = Vector2.new(180, 180),
			Acceleration = Vector3.new(0, -1.5, 0), Drag = 1.5, Size = nseq({ 0, 0.05 }, { 0.15, 0.42, 0.22 }, { 1, 0 }),
			Transparency = nseq({ 0, 0 }, { 0.7, 0.2 }, { 1, 1 }), Color = seq(P.Core, P.Gold, P.Red), LightEmission = 1,
			LightInfluence = 0, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-200, 200),
			ZOffset = 0.4 }, center))
		setp(h.goldTrail, "Brightness", 3.5)
	end
	-- 🔋 rechargé : aura douce autour de la masse tant que le rebond est prêt
	if opt("ReadyFlash") and center then
		h.aura = keep(new("ParticleEmitter", { Name = "FX_ReadyAura", Texture = TEX("Glow"), Rate = 3,
			Lifetime = NumberRange.new(0.5, 0.8), Speed = NumberRange.new(0.2, 0.6), SpreadAngle = Vector2.new(180, 180),
			Size = nseq({ 0, 1.2 }, { 0.5, 2.1 }, { 1, 2.6 }), Transparency = nseq({ 0, 1 }, { 0.4, 0.82 }, { 1, 1 }),
			Color = seq(gold and P.Gold or P.Red), LightEmission = 1, LightInfluence = 0, LockedToPart = true }, center))
	end
	-- 🔥 étincelles de la masse qui racle le sol (un point posé au sol à chaque fois)
	if opt("WalkSparks") and center then
		local at = keep(new("Attachment", { Name = "HammerSparks" }, workspace.Terrain))
		h.sparkAt = at
		h.sparks = keep(new("ParticleEmitter", { Name = "FX_DragSpark", Texture = TEX("Spark"), Enabled = false,
			Lifetime = NumberRange.new(0.18, 0.38), Speed = NumberRange.new(9, 17), SpreadAngle = Vector2.new(32, 32),
			Acceleration = Vector3.new(0, -workspace.Gravity * 0.35, 0), Drag = 1.5, EmissionDirection = Enum.NormalId.Top,
			Orientation = Enum.ParticleOrientation.VelocityParallel, Size = nseq({ 0, 0.16 }, { 1, 0.02 }),
			Color = seq(WHITE, P.Gold or WHITE, Color3.fromRGB(255, 120, 40)), LightEmission = 1, LightInfluence = 0 }, at))
		setp(h.sparks, "Squash", nseq({ 0, 1.6 }, { 1, 0.6 }))
		setp(h.sparks, "Brightness", 3)
		h.sparkFlash = keep(new("ParticleEmitter", { Name = "FX_DragFlash", Texture = TEX("Glow"), Enabled = false,
			Lifetime = NumberRange.new(0.07, 0.1), Speed = NumberRange.new(0), Size = nseq({ 0, 0.9 }, { 1, 0.4 }),
			Transparency = nseq({ 0, 0.3 }, { 1, 1 }), Color = seq(P.Gold or WHITE), LightEmission = 1, LightInfluence = 0 }, at))
		h.sparkDust = keep(new("ParticleEmitter", { Name = "FX_DragDust", Texture = TEX("Smoke4x4"), Enabled = false,
			Lifetime = NumberRange.new(0.35, 0.55), Speed = NumberRange.new(1, 3), SpreadAngle = Vector2.new(50, 50),
			EmissionDirection = Enum.NormalId.Top, Size = nseq({ 0, 0.5 }, { 1, 1.4 }), Transparency = nseq({ 0, 0.7 }, { 1, 1 }),
			Color = seq(Color3.fromRGB(225, 230, 240)), LightInfluence = 1, Rotation = NumberRange.new(0, 360) }, at))
	end

	-- 🏅 pendule du médaillon (verlet à pas fixe : vraie gravité + inertie du marteau, MÊME code que la faux)
	h.medalMotor = handle:FindFirstChild("Motor_Medal")
	local pend = { on = h.medalMotor ~= nil and opt("MedalSwing") }

	-- 🔥 une petite gerbe d'étincelles là où la masse touche le sol (en marchant)
	local function dragSpark(self, now)
		if not self.sparks or not center or Q.scale < 0.3 then return end
		if now < self.nextSpark then return end
		self.nextSpark = now + rnd:NextNumber(0.35, 1.1) / math.max(0.4, Q.scale)
		local c = self.tool.Parent
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		local hrp = c and c:FindFirstChild("HumanoidRootPart")
		if not (hum and hrp) or hum.Health <= 0 then return end
		local v = hrp.AssemblyLinearVelocity
		local hv = Vector3.new(v.X, 0, v.Z)
		if hv.Magnitude < 6 or math.abs(v.Y) > 4 or now < self.flyUntil then return end
		if not self.isLocal then
			local cam = workspace.CurrentCamera
			if not cam or (hrp.Position - cam.CFrame.Position).Magnitude > 70 or Q.scale < 0.75 then return end
		end
		local p = center.WorldPosition
		local hit = groundBelow(p + Vector3.new(0, 0.5, 0), 3.2, c)
		if not hit then return end
		local n = hit.Normal
		local back = -hv.Unit
		local up = (n * 0.75 + back * 0.65).Unit
		local right = up:Cross(back)
		right = right.Magnitude > 1e-3 and right.Unit or Vector3.xAxis
		self.sparkAt.WorldCFrame = CFrame.fromMatrix(hit.Position + n * 0.06, right, up)
		emit(self.sparks, rnd:NextInteger(3, 7))
		emit(self.sparkFlash, 1)
		if rnd:NextNumber() < 0.5 then emit(self.sparkDust, 1) end
	end

	function h:step(dt, now)
		-- traînées de la masse
		local on = now < self.trailUntil
		if self._trailOn ~= on then
			self._trailOn = on
			for _, tr in ipairs(self.trails) do tr.Enabled = on end
		end
		-- lignes de vitesse (salto, vol rapide après un rebond)
		local c = self.tool.Parent
		local hrp = c and c:FindFirstChild("HumanoidRootPart")
		local spd = hrp and hrp.AssemblyLinearVelocity.Magnitude or 0
		local lines = (#self.lines > 0) and Q.scale >= 0.5 and (now < self.linesUntil or (now < self.flyUntil and spd > 45))
		if self._linesOn ~= lines then
			self._linesOn = lines
			for _, t in ipairs(self.lines) do t.Enabled = lines end
		end
		local sr = (lines and Q.scale >= 0.75) and 24 or 0
		if self._streakRate ~= sr then
			self._streakRate = sr
			for _, e in ipairs(self.streaks) do e.Rate = sr end
		end
		-- vitesse de la masse → traînée dorée
		if center then
			local p = center.WorldPosition
			local hv = (self._lastP and dt > 0) and (p - self._lastP).Magnitude / dt or 0
			self._lastP = p
			self._hv = (self._hv or 0) + (hv - (self._hv or 0)) * math.min(1, dt * 10)
			if self.goldTrail then
				local r = math.clamp((self._hv - 3) * 1.4, 0, 45) * Q.scale
				if math.abs(r - (self._gtRate or -1)) > 0.5 then self._gtRate = r ; self.goldTrail.Rate = r end
			end
		end
		-- éclats : le rythme change tout le temps (scintillement au hasard), plus fort pour le doré
		if #self.glints > 0 and now >= self.nextTwinkle then
			self.nextTwinkle = now + rnd:NextNumber(0.15, 0.4)
			for _, g in ipairs(self.glints) do
				g.Rate = self.glintBase * Q.scale * rnd:NextNumber(0.2, self.gold and 2.4 or 1.6)
			end
			if self.gold and rnd:NextNumber() < 0.35 * Q.scale then
				emit(self.glints[rnd:NextInteger(1, #self.glints)], 1)
			end
		end
		-- aura « rechargé »
		if self.aura then
			local a = self.ready and Q.scale >= 0.5
			if self._auraOn ~= a then self._auraOn = a ; self.aura.Enabled = a end
		end
		-- étincelles au sol en marchant
		dragSpark(self, now)
		-- médaillon (copie exacte du pendule de la faux)
		local m = self.medalMotor
		if m and pend.on and m.Part0 then
			local pivotCF = m.Part0.CFrame * m.C0
			local piv = pivotCF.Position
			local L = m:GetAttribute("Length") or 0.6
			local H = 1 / 240
			if not pend.p or (piv - pend.piv).Magnitude > 4 or dt <= 0 or dt > 0.5 then
				local p0 = piv + Vector3.new(0, -L, 0)
				pend.p, pend.pp, pend.piv, pend.ps, pend.pvLast, pend.acc = p0, p0, piv, piv, piv, 0
				pend.spd, pend.still = 0, 1
			end
			local spdM = math.max(0.05, num(E, "MedalSwingSpeed", 0.8))
			local g = Vector3.new(0, -workspace.Gravity * 0.5 * spdM * spdM, 0)
			local fric = math.max(0, num(E, "MedalFriction", 0.09)) * 40
			local restC = math.max(fric, 2.2 * math.sqrt(-g.Y / L))
			local spdK = 1 - math.exp(-H / 0.15)
			local smoothK = 1 - math.exp(-H / 0.05)
			local accP = dt < 0.1 and math.min(pend.acc, 0.1 - dt) or 0
			pend.acc = accP + dt
			local n = math.floor(pend.acc / H)
			local from = pend.piv
			pend.acc -= n * H
			for k = 1, n do
				local raw = from:Lerp(piv, (k * H - accP) / dt)
				pend.ps = pend.ps + (raw - pend.ps) * smoothK
				local pv = pend.ps
				local pvVel = pv - pend.pvLast
				pend.spd += (pvVel.Magnitude / H - pend.spd) * spdK
				pend.still = pend.spd < 1.5 and pend.still + H or 0
				local calm = math.clamp((pend.still - 0.4) / 0.5, 0, 1)
				local keepK = math.exp(-(fric + (restC - fric) * calm * calm * (3 - 2 * calm)) * H)
				local vel = pvVel + ((pend.p - pend.pp) - pvVel) * keepK
				local d = pivotCF:VectorToObjectSpace(pend.p + vel + g * H * H - pv)
				d = d.Magnitude > 1e-6 and d.Unit or Vector3.new(0, -1, 0)
				if d.X < 0.02 then d = Vector3.new(0.02, d.Y, d.Z).Unit end      -- jamais à travers le manche
				if d.Y > 0.57 then                                                 -- jamais par-dessus l'anneau
					local hz = Vector3.new(d.X, 0, d.Z)
					hz = hz.Magnitude > 1e-6 and hz.Unit or Vector3.new(1, 0, 0)
					d = hz * 0.8216 + Vector3.new(0, 0.57, 0)
				end
				pend.pp, pend.p, pend.pvLast = pend.p, pv + pivotCF:VectorToWorldSpace(d) * L, pv
			end
			pend.piv = piv
			local dl = pivotCF:VectorToObjectSpace(pend.p - pend.pvLast)
			dl = dl.Magnitude > 1e-6 and dl.Unit or Vector3.new(0, -1, 0)
			if dl.X < 0.02 then dl = Vector3.new(0.02, dl.Y, dl.Z).Unit end
			local down = Vector3.new(0, -1, 0)
			local ax = down:Cross(dl)
			local ang = math.acos(math.clamp(down:Dot(dl), -1, 1))
			driveMotor(m, ax.Magnitude > 1e-4 and CFrame.fromAxisAngle(ax.Unit, ang) or CFrame.new())
		end
	end

	handles[tool] = h
	startLoop()
	return h
end

function FX.Detach(tool)
	local h = handles[tool]
	if not h then return end
	handles[tool] = nil
	for _, o in ipairs(h.made) do pcall(function() o:Destroy() end) end
	if h.medalMotor then lastT[h.medalMotor] = nil ; pcall(function() h.medalMotor.Transform = CFrame.new() end) end
	stopLoopIfIdle()
end

-- traînées allumées pendant « sec » secondes
function FX.Trails(tool, sec)
	local h = handles[tool]
	if h then h.trailUntil = math.max(h.trailUntil, os.clock() + (sec or 0.8)) end
end
-- lignes de vitesse pendant « sec » secondes ; FX.Flying : tant qu'on vole vite après un rebond
function FX.SpeedLines(tool, sec)
	local h = handles[tool]
	if h then h.linesUntil = math.max(h.linesUntil, os.clock() + (sec or 0.8)) end
end
function FX.Flying(tool, sec)
	local h = handles[tool]
	if h then h.flyUntil = math.max(h.flyUntil, os.clock() + (sec or 1.5)) end
end

function FX.Equip(tool, isLocal)
	FX.Trails(tool, 0.7)
	local handle = tool:FindFirstChild("Handle")
	if handle and isLocal then sfx("Equip", handle) end
end

function FX.Swing(tool, isLocal)
	FX.Trails(tool, 1.25)
	FX.SpeedLines(tool, 0.95)
	local handle = tool:FindFirstChild("Handle")
	if handle then sfx("Swing", handle, isLocal and 1 or 0.6) end
end

-- 🔋 rebond rechargé (true) / en recharge (false) : l'énergie est aspirée dans la masse, puis éclat en étoile
function FX.SetReady(tool, ready, quiet)
	local h = handles[tool]
	if not h then return end
	local was = h.ready
	h.ready = ready == true
	if not h.ready or was or quiet or not opt("ReadyFlash") or not h.center then return end
	local P = h.P
	local at = h.center
	local handle = tool:FindFirstChild("Handle")
	local col = h.gold and P.Gold or P.Red
	local core = P.Core or WHITE
	local list = {}
	local function pe(props, parent)
		local e = new("ParticleEmitter", props, parent or at)
		e.Enabled = false
		e.LightInfluence = 0
		table.insert(list, e)
		return e
	end
	local SUCK = 0.2                                   -- durée de l'aspiration (s)
	-- 1) des filets d'énergie partent d'une sphère autour de la masse et sont aspirés vers elle
	if Q.scale >= 0.35 and handle then
		local R = 3.2
		local ball = new("Part", { Name = "FX_ReadyIn", Shape = Enum.PartType.Ball, Size = Vector3.one * (R * 2), Transparency = 1,
			Anchored = false, CanCollide = false, CanQuery = false, CanTouch = false, Massless = true, CastShadow = false,
			CFrame = at.WorldCFrame }, handle)
		new("WeldConstraint", { Part0 = handle, Part1 = ball }, ball)
		table.insert(list, ball)
		local inE = pe({ Texture = TEX("Streak"), Lifetime = NumberRange.new(SUCK), Speed = NumberRange.new(R / SUCK),
			Size = nseq({ 0, 0.15 }, { 0.45, 0.8 }, { 1, 0.2 }), Transparency = nseq({ 0, 1 }, { 0.35, 0.1 }, { 1, 0.3 }),
			Color = seq(core, col), LightEmission = 1, Orientation = Enum.ParticleOrientation.VelocityParallel,
			LockedToPart = true, Rotation = NumberRange.new(90) }, ball)
		setp(inE, "Shape", Enum.ParticleEmitterShape.Sphere)
		setp(inE, "ShapeStyle", Enum.ParticleEmitterShapeStyle.Surface)
		setp(inE, "ShapeInOut", Enum.ParticleEmitterShapeInOut.Inward)
		setp(inE, "Squash", nseq({ 0, 1.6 }, { 1, 1.6 }))
		setp(inE, "Brightness", 2)
		emit(inE, 14)
		local dots = pe({ Texture = TEX("Glow"), Lifetime = NumberRange.new(SUCK), Speed = NumberRange.new(R * 0.8 / SUCK),
			Size = nseq({ 0, 0.25 }, { 1, 0.1 }), Transparency = nseq({ 0, 0.6 }, { 1, 0 }), Color = seq(core),
			LightEmission = 1, LockedToPart = true }, ball)
		setp(dots, "Shape", Enum.ParticleEmitterShape.Sphere)
		setp(dots, "ShapeStyle", Enum.ParticleEmitterShapeStyle.Surface)
		setp(dots, "ShapeInOut", Enum.ParticleEmitterShapeInOut.Inward)
		emit(dots, 10)
	end
	-- 2) l'éclat : étoile à 4 branches qui tourne un peu, petit halo, rayons fins, scintillement
	local flare = pe({ Texture = TEX("Glow"), Lifetime = NumberRange.new(0.34), Speed = NumberRange.new(0),
		Size = nseq({ 0, 0.4 }, { 0.22, 4.6 }, { 1, 0 }), Transparency = nseq({ 0, 0 }, { 1, 0.5 }), Color = seq(WHITE, col),
		LightEmission = 1, LockedToPart = true, RotSpeed = NumberRange.new(70) })
	setp(flare, "Squash", nseq({ 0, 2.7 }, { 1, 2.7 }))
	setp(flare, "Brightness", 3)
	local halo = pe({ Texture = TEX("Glow"), Lifetime = NumberRange.new(0.26), Speed = NumberRange.new(0),
		Size = nseq({ 0, 1 }, { 0.3, 3.4 }, { 1, 2.2 }), Transparency = nseq({ 0, 0.25 }, { 1, 1 }), Color = seq(core, col),
		LightEmission = 1, LockedToPart = true })
	setp(halo, "Brightness", 2)
	local rays = pe({ Texture = TEX("Rays"), Lifetime = NumberRange.new(0.35, 0.5), Speed = NumberRange.new(0.01),
		SpreadAngle = Vector2.new(180, 180), Orientation = Enum.ParticleOrientation.VelocityParallel,
		Size = nseq({ 0, 4.5 }, { 1, 1.2 }), Transparency = nseq({ 0, 1 }, { 0.12, 0.2 }, { 1, 1 }), Color = seq(WHITE, col),
		LightEmission = 1, LockedToPart = true, Rotation = NumberRange.new(90) })
	local twinkle = pe({ Texture = TEX("Sparkle"), Lifetime = NumberRange.new(0.35, 0.6), Speed = NumberRange.new(4, 9),
		SpreadAngle = Vector2.new(180, 180), Drag = 5, Size = nseq({ 0, 0.7 }, { 1, 0 }), Color = seq(core, P.Gold or WHITE),
		LightEmission = 1, Rotation = NumberRange.new(0, 360) })
	flip(twinkle, "Sparkle")
	setp(twinkle, "Brightness", 2.5)
	local light = new("PointLight", { Color = col, Brightness = 0, Range = 10, Shadows = false }, at)
	table.insert(list, light)
	local one = 1 / math.max(Q.scale, 0.01)
	task.delay(Q.scale >= 0.35 and SUCK or 0, function()
		if not at.Parent then return end
		flare.Rotation = NumberRange.new(0) ; emit(flare, 1, one)
		flare.Rotation = NumberRange.new(90) ; emit(flare, 1, one)
		emit(halo, 1, one) ; emit(rays, 4) ; emit(twinkle, 10)
		light.Brightness = 3.5
		TweenService:Create(light, TweenInfo.new(0.4, Enum.EasingStyle.Quad), { Brightness = 0 }):Play()
		-- la masse s'illumine un instant (contour + remplissage qui s'efface)
		if Q.scale >= 0.5 then
			local hl = new("Highlight", { Name = "FX_ReadyGlow", Adornee = tool, FillColor = col, OutlineColor = core,
				FillTransparency = 0.5, OutlineTransparency = 0.25, DepthMode = Enum.HighlightDepthMode.Occluded }, tool)
			TweenService:Create(hl, TweenInfo.new(0.45, Enum.EasingStyle.Quad), { FillTransparency = 1, OutlineTransparency = 1 }):Play()
			Debris:AddItem(hl, 0.5)
		end
	end)
	task.delay(1.1, function()
		for _, e in ipairs(list) do e:Destroy() end
	end)
end

-- ════════════════════════════════════════════════════════════════
-- 💥 IMPACT + REBOND (pos = point d'impact, up = normale du sol ; air = rebond lancé en plein vol)
--    [v178] fait main : le sol se soulève (cailloux de la même matière que le sol), mottes projetées,
--    croissants de souffle, onde texturée, couronne de poussière / neige, étincelles en traits, rayons
-- ════════════════════════════════════════════════════════════════
local function floorUnder(pos, up)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.IgnoreWater = true
	local ex = { folder() }
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl.Character then table.insert(ex, pl.Character) end
	end
	params.FilterDescendantsInstances = ex
	local r = workspace:Raycast(pos + up * 2, -up * 5, params)
	if not r then return nil end
	local mat, col = r.Material, Color3.fromRGB(232, 238, 246)
	if r.Instance == workspace.Terrain then
		local ok, c = pcall(function() return workspace.Terrain:GetMaterialColor(r.Material) end)
		if ok and c then col = c end
	elseif r.Instance:IsA("BasePart") then
		col = r.Instance.Color
	end
	if mat == Enum.Material.Air or mat == Enum.Material.Water or mat == Enum.Material.Neon or mat == Enum.Material.ForceField
		or mat == Enum.Material.Glass then
		mat = Enum.Material.Snow
	end
	return { pos = r.Position, mat = mat, col = col }
end
local function rockPart(size, mat, col, cf)
	return new("Part", { Name = "FX_Rock", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
		CastShadow = Q.scale >= 0.75, Material = mat, Color = col, Size = size, CFrame = cf,
		TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth }, folder())
end
-- cailloux plantés en cercle, penchés vers l'extérieur : ils jaillissent du sol, restent un instant, puis s'enfoncent
local function rockRing(base, fl, n, radius, big)
	for i = 1, n do
		local a = (i / n) * math.pi * 2 + rnd:NextNumber(-0.18, 0.18)
		local d = base:VectorToWorldSpace(Vector3.new(math.cos(a), 0, math.sin(a)))
		local up = base.UpVector
		local s = rnd:NextNumber(0.85, 1.2) * big
		local size = Vector3.new(rnd:NextNumber(1.1, 1.9), rnd:NextNumber(1.0, 1.7), rnd:NextNumber(0.9, 1.6)) * s
		local at = fl.pos + d * (radius * rnd:NextNumber(0.9, 1.1))
		local final = CFrame.lookAt(at, at + d, up) * CFrame.Angles(-math.rad(rnd:NextNumber(30, 55)), rnd:NextNumber(-0.4, 0.4), rnd:NextNumber(-0.3, 0.3))
		final = final + up * (size.Y * 0.18)
		local buried = final - up * (size.Y + 0.3)
		local c = fl.col:Lerp(Color3.new(0, 0, 0), rnd:NextNumber(0.02, 0.16))
		local p = rockPart(size, fl.mat, c, buried)
		TweenService:Create(p, TweenInfo.new(0.09, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { CFrame = final }):Play()
		task.delay(0.75 + rnd:NextNumber(0, 0.3), function()
			if p.Parent then
				TweenService:Create(p, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
					{ CFrame = final - up * (size.Y + 0.6), Size = size * 0.6 }):Play()
			end
		end)
		Debris:AddItem(p, 1.7)
	end
end
-- mottes projetées en cloche : elles retombent, restent au sol et s'effacent (une seule boucle, 1 s max)
local function clods(base, fl, n)
	local list = {}
	local up = base.UpVector
	for _ = 1, n do
		local s = rnd:NextNumber(0.35, 0.75)
		local p = rockPart(Vector3.new(s, s * rnd:NextNumber(0.6, 1), s * rnd:NextNumber(0.7, 1.2)), fl.mat,
			fl.col:Lerp(Color3.new(0, 0, 0), rnd:NextNumber(0, 0.15)), CFrame.new(fl.pos + up * 0.4) * CFrame.Angles(rnd:NextNumber(0, 6), rnd:NextNumber(0, 6), 0))
		local a = rnd:NextNumber(0, math.pi * 2)
		local d = base:VectorToWorldSpace(Vector3.new(math.cos(a), 0, math.sin(a)))
		table.insert(list, { p = p, v = d * rnd:NextNumber(12, 24) + up * rnd:NextNumber(16, 26),
			spin = Vector3.new(rnd:NextNumber(-12, 12), rnd:NextNumber(-12, 12), rnd:NextNumber(-12, 12)) })
	end
	local g = -up * (workspace.Gravity * 0.55)
	local t0 = os.clock()
	local conn
	conn = RunService.Heartbeat:Connect(function(dt)
		local k = os.clock() - t0
		for _, c in ipairs(list) do
			if c.p.Parent and c.v then
				c.v += g * dt
				local cf = c.p.CFrame + c.v * dt
				if (cf.Position - fl.pos):Dot(up) < c.p.Size.Y * 0.3 and c.v:Dot(up) < 0 then
					c.v = nil                                  -- posée au sol
				else
					c.p.CFrame = cf * CFrame.Angles(c.spin.X * dt, c.spin.Y * dt, c.spin.Z * dt)
				end
			end
			if k > 0.7 and c.p.Parent then c.p.Transparency = math.min(1, (k - 0.7) / 0.3) end
		end
		if k > 1 then
			conn:Disconnect()
			for _, c in ipairs(list) do c.p:Destroy() end
		end
	end)
end

function FX.Splash(tool, pos, up, isLocal, air)
	if not opt("GroundSplash") then return end
	local gold = tool and tool:GetAttribute("Gold") == true
	local P = palette(gold)
	local mul = isLocal and 1 or 0.7
	if tool then FX.Trails(tool, 1.1) ; FX.Flying(tool, 1.6) end
	up = (typeof(up) == "Vector3" and up.Magnitude > 0.1) and up.Unit or Vector3.new(0, 1, 0)
	local rx = math.abs(up.Y) < 0.95 and up:Cross(Vector3.yAxis).Unit or Vector3.xAxis
	local base = CFrame.fromMatrix(pos, rx, up)
	local fl = floorUnder(pos, up)                     -- nil = pas de sol sous l'impact (rebond en plein vol)
	if fl then base = base.Rotation + fl.pos end
	local a = anchorAt(base + up * 0.15, 3.4)
	local at = new("Attachment", { Name = "FX_At" }, a)
	local rad = new("Attachment", { Name = "FX_Radial" }, a)
	local function pe(props, parent)
		local e = new("ParticleEmitter", props, parent or at)
		e.Enabled = false
		e.LightInfluence = props.LightInfluence or 0
		return e
	end
	-- émet n particules réparties tout autour (à plat, un peu relevées) en tournant l'attache entre chaque
	local function radial(e, n, tilt0, tilt1)
		local k = math.floor(n * Q.scale * mul + 0.5)
		if k < 1 then return end
		local off = rnd:NextNumber(0, math.pi * 2)
		for i = 1, k do
			local ang = off + (i / k) * math.pi * 2 + rnd:NextNumber(-0.25, 0.25) * (math.pi * 2 / k)
			rad.CFrame = CFrame.Angles(0, ang, 0) * CFrame.Angles(rnd:NextNumber(tilt0, tilt1), 0, 0)
			e:Emit(1)
		end
	end
	local mainC = gold and P.Gold or P.Red
	local core = P.Core or WHITE
	local big = air and 0.75 or 1

	-- 1) flash très bref au point d'impact
	local flash = pe({ Texture = TEX("Glow"), Lifetime = NumberRange.new(0.12), Speed = NumberRange.new(0),
		Size = nseq({ 0, 6 }, { 0.5, 11 }, { 1, 12 }), Transparency = nseq({ 0, 0.05 }, { 1, 1 }), Color = seq(WHITE, core, mainC),
		LightEmission = 1 })
	setp(flash, "Brightness", 4)
	-- 2) croissants de souffle qui partent à plat tout autour (2 vagues)
	local cres = pe({ Texture = TEX("Crescent"), Lifetime = NumberRange.new(0.2, 0.32), Speed = NumberRange.new(55, 85),
		Drag = 9, Size = nseq({ 0, 2.2 * big }, { 1, 5.8 * big }), Transparency = nseq({ 0, 0 }, { 0.55, 0.15 }, { 1, 1 }),
		Color = seq(WHITE, core, mainC), LightEmission = 1, Orientation = Enum.ParticleOrientation.VelocityParallel,
		EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(3, 3), Rotation = NumberRange.new(-90) }, rad)
	flip(cres, "Crescent")
	setp(cres, "Brightness", 2)
	-- 3) onde texturée au sol (une seule, pas un simple anneau) + onde éclatée plus large
	local wave = pe({ Texture = TEX("SurfaceWave"), Lifetime = NumberRange.new(0.3), Speed = NumberRange.new(0.01),
		Size = nseq({ 0, 5 }, { 1, (air and 19 or 28) }), Transparency = nseq({ 0, 0 }, { 0.35, 0.1 }, { 1, 1 }),
		Color = seq(core, mainC), LightEmission = 1, Rotation = NumberRange.new(0, 360),
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top })
	flip(wave, "SurfaceWave")
	setp(wave, "Brightness", 2)
	local scatter = pe({ Texture = TEX("ScatterWave"), Lifetime = NumberRange.new(0.38), Speed = NumberRange.new(0.01),
		Size = nseq({ 0, 2 }, { 1, (air and 16 or 24) }), Transparency = nseq({ 0, 0.1 }, { 0.7, 0.35 }, { 1, 1 }),
		Color = seq(WHITE, mainC), LightEmission = 1, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60),
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top })
	-- 4) étincelles en traits, projetées en éventail vers le haut
	local streaks = pe({ Texture = TEX("Streak"), Lifetime = NumberRange.new(0.18, 0.34), Speed = NumberRange.new(60, 110),
		Drag = 6, Size = nseq({ 0, 0 }, { 0.1, 1.5 }, { 1, 0 }), Color = seq(WHITE, P.Gold or WHITE), LightEmission = 1,
		Orientation = Enum.ParticleOrientation.VelocityParallel, EmissionDirection = Enum.NormalId.Front,
		SpreadAngle = Vector2.new(4, 4), Rotation = NumberRange.new(90),
		Acceleration = Vector3.new(0, -workspace.Gravity * 0.25, 0) }, rad)
	setp(streaks, "Squash", nseq({ 0, 2.2 }, { 1, 0.4 }))
	-- 5) couronne de poussière / neige qui roule au sol (couleur du sol)
	local dust
	if fl then
		local dc = gold and P.Gold or fl.col:Lerp(P.Snow or WHITE, 0.55)
		dust = pe({ Texture = TEX("Smoke4x4"), Lifetime = NumberRange.new(0.6, 1.0), Speed = NumberRange.new(20, 34),
			Drag = 5, Size = nseq({ 0, 2.4 }, { 1, 6.5 }), Transparency = nseq({ 0, 0.25 }, { 0.5, 0.55 }, { 1, 1 }),
			Color = seq(dc), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-35, 35),
			EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(6, 6) }, rad)
		flip(dust, "Smoke4x4")
	end
	-- 6) REBOND : colonne de vent sous les pieds (traits qui montent) + rayons de lumière brefs
	local upLines = pe({ Texture = TEX("Streak"), Lifetime = NumberRange.new(0.14, 0.24), Speed = NumberRange.new(45, 70),
		SpreadAngle = Vector2.new(10, 10), Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(90),
		Size = nseq({ 0, 0.9 }, { 1, 0.2 }), Transparency = nseq({ 0, 0.3 }, { 1, 1 }), Color = seq(WHITE, core),
		LightEmission = 0.8, EmissionDirection = Enum.NormalId.Top })
	setp(upLines, "Squash", nseq({ 0, 2.4 }, { 1, 2.4 }))
	local rays = pe({ Texture = TEX("Rays"), Lifetime = NumberRange.new(0.3, 0.45), Speed = NumberRange.new(0.01),
		SpreadAngle = Vector2.new(35, 35), Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(90),
		Size = nseq({ 0, 11 * big }, { 1, 3 }), Transparency = nseq({ 0, 1 }, { 0.1, 0.25 }, { 1, 1 }), Color = seq(WHITE, mainC),
		LightEmission = 1, EmissionDirection = Enum.NormalId.Top })
	-- 7) éclats colorés (moins qu'avant, ils accompagnent les cailloux)
	local shardCols = gold and { P.Gold, core } or { P.Red, P.Gold, P.Green }
	local shards = {}
	for _, c in ipairs(shardCols) do
		table.insert(shards, pe({ Texture = TEX("Shard"), Lifetime = NumberRange.new(0.45, 0.85), Speed = NumberRange.new(26, 46),
			SpreadAngle = Vector2.new(70, 70), Acceleration = Vector3.new(0, -workspace.Gravity * 0.35, 0), Drag = 2.5,
			Size = nseq({ 0, 0.9 }, { 1, 0 }), Color = seq(c), LightEmission = 0.85, Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-300, 300), EmissionDirection = Enum.NormalId.Top }))
	end
	-- 8) neige (normal) / scintillement doré (doré)
	local snow, twinkle
	if fl and not gold and opt("SnowFlakes") then
		snow = pe({ Texture = TEX("Snow"), Lifetime = NumberRange.new(1.0, 1.6), Speed = NumberRange.new(10, 20),
			SpreadAngle = Vector2.new(60, 60), Acceleration = Vector3.new(0, -9, 0), Drag = 1.5,
			Size = nseq({ 0, 0.35 }, { 1, 0.2 }), Transparency = nseq({ 0, 0 }, { 0.8, 0.2 }, { 1, 1 }), Color = seq(P.Snow),
			LightEmission = 0.4, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-90, 90),
			EmissionDirection = Enum.NormalId.Top })
	end
	if gold then
		twinkle = pe({ Texture = TEX("Sparkle"), Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(12, 26),
			SpreadAngle = Vector2.new(80, 80), Drag = 2.5, Size = nseq({ 0, 1.1 }, { 1, 0 }), Color = seq(core, P.Gold),
			LightEmission = 1, Rotation = NumberRange.new(0, 360), EmissionDirection = Enum.NormalId.Top })
		flip(twinkle, "Sparkle")
		setp(twinkle, "Brightness", 3)
	end
	local light = new("PointLight", { Color = mainC, Brightness = 6, Range = 22, Shadows = false }, at)
	TweenService:Create(light, TweenInfo.new(0.35, Enum.EasingStyle.Quad), { Brightness = 0 }):Play()

	local one = 1 / math.max(Q.scale, 0.01)
	emit(flash, 1, one) ; emit(wave, 1, one)
	if Q.scale >= 0.5 then emit(scatter, 1, one) end
	radial(cres, 10, 0.02, 0.12)
	radial(streaks, 14, 0.35, 1.0)
	if dust then radial(dust, 14, 0.04, 0.2) end
	emit(upLines, 10 * mul) ; emit(rays, 3, mul)
	for _, s in ipairs(shards) do emit(s, (air and 4 or 6) * mul) end
	if snow then emit(snow, 16 * mul) end
	if twinkle then emit(twinkle, 18 * mul) end
	-- le sol se soulève (pas en plein vol, et allégé sur les petites machines)
	if fl and Q.scale >= 0.35 then
		local n = math.floor((isLocal and 9 or 6) * math.min(1, Q.scale + 0.25) + 0.5)
		rockRing(base, fl, n, air and 3.2 or 4.2, big)
		if Q.scale >= 0.5 then clods(base, fl, isLocal and 7 or 4) end
	end
	-- 2e vague de croissants, plus petite (effet « boum » en deux temps)
	if Q.scale >= 0.5 then
		task.delay(0.06, function()
			if cres.Parent then
				cres.Size = nseq({ 0, 1.4 * big }, { 1, 3.8 * big })
				radial(cres, 8, 0.05, 0.25)
			end
		end)
	end
	sfx("Slam", a, isLocal and 1 or 0.6)
end

return FX
