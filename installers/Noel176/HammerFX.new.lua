--[[
	✨ HammerFX — effets du Shockwave Hammer (LOCAL : chaque joueur les crée chez lui, rien n'est répliqué)
	📍 ReplicatedStorage ▸ HammerFX   (ModuleScript, placé par l'installeur Noel176)

	  • TRAÎNÉES sur la masse (comme la faux) pendant la sortie, le tour et le slam
	  • ÉCLABOUSSURE au sol au rebond : onde, éclats rouge + or + vert, étincelles, poussière, un peu de neige
	    (marteau DORÉ : tout en or, comme la faux dorée)
	  • MÉDAILLON numéroté en vrai pendule (même simulation que la faux)
	  • étoiles qui scintillent sur le marteau doré
	Textures : celles de la faux (SCYTHE_CONFIG ▸ Textures) sauf si HAMMER_CONFIG ▸ Textures en donne une autre.
	Aucune boucle permanente : la mise à jour par image ne tourne QUE quand au moins un marteau est en main.
--]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local Debris            = game:GetService("Debris")

local Config = require(ReplicatedStorage:WaitForChild("HAMMER_CONFIG"))
local FX = {}

local LOW = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local PSCALE = LOW and ((Config.LowEnd or {}).ParticleScale or 0.5) or 1
local E = Config.Effects or {}
local G = Config.Glow or {}
local function opt(name) return E[name] ~= false end
local function num(t, k, d) local v = t and t[k] ; return type(v) == "number" and v or d end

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

local function palette(gold)
	local key = gold and "Gold" or "Normal"
	return (Config.Colors and Config.Colors[key]) or {}
end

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
local function emit(e, n) e:Emit(math.max(1, math.floor(n * PSCALE + 0.5))) end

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

-- [Noel176] son en boucle (la masse qui racle le sol en courant) : nil si aucun Id dans la config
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
	local h = { tool = tool, gold = gold, P = P, isLocal = isLocal, made = made, trailUntil = -99 }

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

	-- 🌠 traînées de la masse (2 rubans aux 2 bouts de la masse + 1 au centre), allumées pendant les gestes
	h.trails = {}
	if opt("HeadTrails") then
		local pairs_ = { { "TrailA1", "TrailA2" }, { "TrailB1", "TrailB2" } }
		for i, pr in ipairs(pairs_) do
			local a0, a1 = handle:FindFirstChild(pr[1]), handle:FindFirstChild(pr[2])
			if a0 and a1 then
				local col = gold and seq(P.Core, P.Gold, P.Red) or (i == 1 and seq(P.Core, P.Red, P.Gold) or seq(P.Core, P.Green, P.Gold))
				local tr = keep(new("Trail", { Name = "FX_HeadTrail" .. i, Attachment0 = a0, Attachment1 = a1, Texture = TEX("Slash"),
					Lifetime = 0.22, LightEmission = 0.9, LightInfluence = 0, FaceCamera = false, MinLength = 0.05,
					Color = col, Transparency = nseq({ 0, 0.25 }, { 0.6, 0.7 }, { 1, 1 }), WidthScale = nseq({ 0, 1 }, { 1, 0.2 }),
					Enabled = false }, handle))
				setp(tr, "Brightness", gold and 3 or 2)
				table.insert(h.trails, tr)
			end
		end
	end

	-- ⭐ [Noel176] éclats qui scintillent sur l'or de la masse (centre + 4 coins) : marteau doré = beaucoup, normal = un peu
	h.glints = {}
	local glintOn = gold and opt("GoldStars") or (not gold and opt("NormalGlints"))
	if glintOn then
		local rate = (gold and num(E, "GoldGlintRate", 3) or num(E, "NormalGlintRate", 1.2)) * PSCALE
		for _, nm in ipairs({ "HeadCenter", "TrailA1", "TrailA2", "TrailB1", "TrailB2" }) do
			local at = handle:FindFirstChild(nm)
			if at and rate > 0 then
				local g = keep(new("ParticleEmitter", { Name = "FX_GoldGlint", Texture = TEX("Star"), Rate = rate,
					Lifetime = NumberRange.new(0.25, 0.5), Speed = NumberRange.new(0.6, 1.6), Drag = 6,
					SpreadAngle = Vector2.new(180, 180), Size = nseq({ 0, 0 }, { 0.35, gold and 0.75 or 0.55 }, { 1, 0 }),
					Color = seq(P.Core, P.Gold), LightEmission = 1, LightInfluence = 0, Rotation = NumberRange.new(0, 360),
					RotSpeed = NumberRange.new(-120, 120), ZOffset = 0.6 }, at))
				setp(g, "Brightness", gold and 3.5 or 2.5)
				table.insert(h.glints, g)
			end
		end
		h.stars = h.glints[1]
	end

	-- 🏅 pendule du médaillon (verlet à pas fixe : vraie gravité + inertie du marteau, comme la faux)
	h.medalMotor = handle:FindFirstChild("Motor_Medal")
	local pend = { on = h.medalMotor ~= nil and opt("MedalSwing") }

	function h:step(dt, now)
		local on = now < self.trailUntil
		if self._trailOn ~= on then
			self._trailOn = on
			for _, tr in ipairs(self.trails) do tr.Enabled = on end
		end
		local m = self.medalMotor
		if m and pend.on and m.Part0 then
			local pivotCF = m.Part0.CFrame * m.C0
			local piv = pivotCF.Position
			local L = m:GetAttribute("Length") or 0.6
			local H = 1 / 240
			if not pend.p or (piv - pend.piv).Magnitude > 6 or dt <= 0 or dt > 0.5 then
				local p0 = piv + Vector3.new(0, -L, 0)
				pend.p, pend.pp, pend.piv, pend.ps, pend.pvLast, pend.acc = p0, p0, piv, piv, piv, 0
				pend.spd, pend.still = 0, 1
			end
			local spd = math.max(0.05, num(E, "MedalSwingSpeed", 0.8))
			local g = Vector3.new(0, -workspace.Gravity * 0.5 * spd * spd, 0)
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

function FX.Equip(tool, isLocal)
	FX.Trails(tool, 0.6)
	local handle = tool:FindFirstChild("Handle")
	if handle and isLocal then sfx("Equip", handle) end
end

function FX.Swing(tool, isLocal)
	FX.Trails(tool, 1.05)
	local handle = tool:FindFirstChild("Handle")
	if handle then sfx("Swing", handle, isLocal and 1 or 0.6) end
end

-- ════════════════════════════════════════════════════════════════
-- 💥 ÉCLABOUSSURE AU SOL (pos = point d'impact, up = normale du sol)
-- ════════════════════════════════════════════════════════════════
function FX.Splash(tool, pos, up, isLocal)
	if not opt("GroundSplash") then return end
	local gold = tool and tool:GetAttribute("Gold") == true
	local P = palette(gold)
	up = (typeof(up) == "Vector3" and up.Magnitude > 0.1) and up.Unit or Vector3.new(0, 1, 0)
	local rx = math.abs(up.Y) < 0.95 and up:Cross(Vector3.yAxis).Unit or Vector3.xAxis
	local cf = CFrame.fromMatrix(pos + up * 0.15, rx, up)
	local a = anchorAt(cf, 3.2)
	local at = new("Attachment", { Name = "FX_At" }, a)
	local list = {}
	local function pe(props)
		local e = new("ParticleEmitter", props, at)
		e.Enabled = false
		e.LightInfluence = props.LightInfluence or 0
		table.insert(list, e)
		return e
	end
	-- 1) onde au sol (anneau qui s'élargit, à plat)
	local ring = pe({ Texture = TEX("Ring"), Lifetime = NumberRange.new(0.45), Speed = NumberRange.new(0.01),
		Size = nseq({ 0, 1 }, { 1, 26 }), Transparency = nseq({ 0, 0.1 }, { 0.7, 0.6 }, { 1, 1 }),
		Color = gold and seq(P.Core, P.Gold) or seq(P.Core, P.Red), LightEmission = 1,
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top })
	setp(ring, "Brightness", 2.5)
	local ring2 = pe({ Texture = TEX("Ring"), Lifetime = NumberRange.new(0.6), Speed = NumberRange.new(0.01),
		Size = nseq({ 0, 0.5 }, { 1, 18 }), Transparency = nseq({ 0, 0.3 }, { 1, 1 }),
		Color = gold and seq(P.Gold) or seq(P.Green), LightEmission = 1,
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top })
	-- 2) éclats colorés projetés (rouge + or + vert ; doré = or)
	local shardCols = gold and { P.Gold, P.Core, P.Red } or { P.Red, P.Gold, P.Green }
	local shards = {}
	for _, c in ipairs(shardCols) do
		table.insert(shards, pe({ Texture = TEX("Shard"), Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(28, 46),
			SpreadAngle = Vector2.new(70, 70), Acceleration = Vector3.new(0, -workspace.Gravity * 0.35, 0), Drag = 2.5,
			Size = nseq({ 0, 0.9 }, { 1, 0 }), Color = seq(c), LightEmission = 0.8, Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-300, 300), EmissionDirection = Enum.NormalId.Top }))
	end
	-- 3) étincelles + flash
	local sparks = pe({ Texture = TEX("Spark"), Lifetime = NumberRange.new(0.25, 0.5), Speed = NumberRange.new(30, 60),
		SpreadAngle = Vector2.new(85, 85), Drag = 4, Size = nseq({ 0, 0.6 }, { 1, 0 }),
		Color = seq(P.Core, P.Gold), LightEmission = 1, EmissionDirection = Enum.NormalId.Top })
	local flash = pe({ Texture = TEX("Glow"), Lifetime = NumberRange.new(0.18), Speed = NumberRange.new(0),
		Size = nseq({ 0, 6 }, { 1, 13 }), Transparency = nseq({ 0, 0.2 }, { 1, 1 }), Color = seq(P.Core, gold and P.Gold or P.Red),
		LightEmission = 1 })
	setp(flash, "Brightness", 3)
	-- 4) poussière / neige soulevée (anneau de fumée qui roule au sol)
	local smoke = pe({ Texture = TEX("Smoke4x4"), Lifetime = NumberRange.new(0.7, 1.1), Speed = NumberRange.new(14, 22),
		SpreadAngle = Vector2.new(88, 88), Drag = 3.5, Size = nseq({ 0, 2.2 }, { 1, 5 }),
		Transparency = nseq({ 0, 0.35 }, { 1, 1 }), Color = gold and seq(P.Gold, P.Core) or seq(P.Snow, Color3.fromRGB(200, 215, 230)),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40), EmissionDirection = Enum.NormalId.Top })
	if custom("Smoke4x4") then
		setp(smoke, "FlipbookLayout", Enum.ParticleFlipbookLayout.Grid4x4)
		setp(smoke, "FlipbookMode", Enum.ParticleFlipbookMode.OneShot)
	end
	-- 5) un peu de neige (marteau normal) — flocons qui retombent doucement
	local snow
	if not gold and opt("SnowFlakes") then
		snow = pe({ Texture = TEX("Snow"), Lifetime = NumberRange.new(1.0, 1.6), Speed = NumberRange.new(10, 20),
			SpreadAngle = Vector2.new(60, 60), Acceleration = Vector3.new(0, -9, 0), Drag = 1.5,
			Size = nseq({ 0, 0.35 }, { 1, 0.2 }), Transparency = nseq({ 0, 0 }, { 0.8, 0.2 }, { 1, 1 }), Color = seq(P.Snow),
			LightEmission = 0.4, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-90, 90),
			EmissionDirection = Enum.NormalId.Top })
	end
	-- étoiles dorées en plus (marteau doré, comme la faux)
	local stars
	if gold then
		stars = pe({ Texture = TEX("Star"), Lifetime = NumberRange.new(0.6, 1.0), Speed = NumberRange.new(12, 24),
			SpreadAngle = Vector2.new(75, 75), Drag = 2, Size = nseq({ 0, 0.8 }, { 1, 0 }), Color = seq(P.Core, P.Gold),
			LightEmission = 1, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-120, 120),
			EmissionDirection = Enum.NormalId.Top })
		setp(stars, "Brightness", 2.5)
	end
	-- lumière brève
	local light = new("PointLight", { Color = gold and P.Gold or P.Red, Brightness = 4, Range = 16, Shadows = false }, at)
	task.delay(0.25, function() if light.Parent then light:Destroy() end end)

	emit(ring, 1) ; emit(ring2, 1) ; emit(flash, 1)
	for _, s in ipairs(shards) do emit(s, 9) end
	emit(sparks, 22) ; emit(smoke, 14)
	if snow then emit(snow, 18) end
	if stars then emit(stars, 14) end
	sfx("Slam", a, isLocal and 1 or 0.6)
end

return FX
