--[[
	🎬 SantaCinematics — la cinématique du grand sapin qui s'illumine (fin de la quête des rennes)   [SantaQuest172]
	📍 ServerScriptService ▸ SantaQuest   (ModuleScript)
	   Le serveur le copie dans le PlayerGui des joueurs qui ont accès aux quêtes.

	Tout est LOCAL : seul le joueur qui finit la quête voit la scène, et SON sapin reste illuminé ensuite.
	Mêmes effets que la cinématique de Jack (sons, étoiles, feux d'artifice), en couleurs de Noël.

	🎄 LE SAPIN : celui le plus proche de Santa
	   • si tu as mis le tag « SantaTree » sur ton sapin (Tag Editor de Studio), c'est lui ;
	   • sinon le plus grand objet dont le nom contient un des mots de SANTA_CONFIG ▸ reindeer ▸ Tree ▸ Names.
	🔊 SONS : les mêmes IDs que Jack ; « Jingle » / « Bell » = colle ici un son de grelots si tu en as un.
--]]

local M = {}

M.Sounds = {
	Charge     = "123756402217437",
	Cast       = "75300135616235",
	Sky        = "9085909202",
	Firework   = "108875729772405",
	Pop        = "140323850218372",
	Celebrate  = "1846942308",
	PageIn     = "7457080717",
	PageGet    = "122835655736085",
	AllFound   = "138121518391022",
	Bell       = "7457080717",     -- petit carillon (un renne relève la tête)
	Jingle     = "7457080717",     -- grelots (un renne s'envole, les cadeaux arrivent chez Santa)
	Twinkle    = "7457080717",     -- une ampoule s'allume
}
M.SoundPitch = 0.95
M.SoundHighGain = 0
M.SoundVolume = 0.8
M.LoudSounds = { Cast = true, Charge = true, Firework = true }

M.Textures = {
	Glow       = "133344173218238",
	Star       = "134243357474323",
	Spark      = "115283803090853",
	Ring       = "95228155227769",
	Smoke4x4   = "97241076326271",
	Burst4x4   = "118142840283599",
}

-- 🎄 les guirlandes
M.Lights = {
	Count = 70,                 -- ampoules sur le sapin (moins sur mobile)
	Turns = 5.5,                -- tours de spirale de bas en haut
	Size = 0.55,                -- taille d'une ampoule (studs ; grandit avec les très grands sapins)
	Colors = { Color3.fromRGB(255, 70, 70), Color3.fromRGB(255, 214, 90), Color3.fromRGB(80, 220, 120),
		Color3.fromRGB(90, 160, 255), Color3.fromRGB(255, 140, 220), Color3.fromRGB(255, 255, 255) },
	Glow = 10,                  -- PointLights réparties sur le sapin
	Twinkle = 0.35,             -- part des ampoules qui scintillent
	MinHeight = 12,             -- un « sapin » plus petit est ignoré (déco)
}

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local Lighting          = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local UserInputService  = game:GetService("UserInputService")

local player = Players.LocalPlayer
local ROOT = script.Parent

local C_OR  = Color3.fromRGB(255, 190, 60)    -- (Noël : doré)
local C_YE  = Color3.fromRGB(255, 222, 120)
local C_PU  = Color3.fromRGB(222, 48, 58)     -- (Noël : rouge)
local C_LAV = Color3.fromRGB(236, 246, 255)   -- (Noël : neige)
local C_PK  = Color3.fromRGB(255, 120, 200)
local C_GR  = Color3.fromRGB(80, 200, 110)
local C_WH  = Color3.new(1, 1, 1)

local LOW_END = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local function q(n) return LOW_END and math.max(1, math.floor(n * 0.55)) or n end

-- ════════════════════════════════════════════════════════════════
-- 🧰 OUTILS
-- ════════════════════════════════════════════════════════════════
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
local function smooth(u) u = math.clamp(u, 0, 1) return u * u * (3 - 2 * u) end
local function backOut(u)
	u = math.clamp(u, 0, 1)
	local c1 = 1.70158 ; local c3 = c1 + 1
	return 1 + c3 * (u - 1) ^ 3 + c1 * (u - 1) ^ 2
end
local function lerp(a, b, u) return a + (b - a) * u end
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
local function setp(o, k, v) pcall(function() o[k] = v end) end      -- propriétés récentes : jamais bloquant

-- ── textures : les tiennes si uploadées, sinon celles de Roblox ──
local BUILTIN = {
	Glow = "rbxasset://textures/particles/forcefield_glow_main.dds",
	Star = "rbxasset://textures/particles/sparkles_main.dds",
	Spark = "rbxasset://textures/particles/sparkles_main.dds",
	Ring = "rbxasset://textures/particles/explosion01_shockwave_main.dds",
	Smoke4x4 = "rbxasset://textures/particles/smoke_main.dds",
	Burst4x4 = "rbxasset://textures/particles/explosion01_core_main.dds",
	BeamEnergy = "rbxasset://textures/particles/sparkles_main.dds",
	BeamSwirl = "rbxasset://textures/particles/forcefield_vortex_main.dds",
	Wisp = "",
	Ray = "rbxasset://textures/particles/forcefield_glow_main.dds",
}
local function custom(name)
	local id = M.Textures[name]
	if type(id) == "number" then id = tostring(id) end
	if type(id) == "string" and id ~= "" then
		if not id:find("rbxasset") then id = "rbxassetid://" .. id end
		return id
	end
	return nil
end
local function TEX(name) return custom(name) or BUILTIN[name] or "" end
M.Tex = TEX
-- flipbook : seulement avec ta texture (les textures Roblox ne sont pas des planches 4x4)
local function flip(e, name, fps, mode)
	if custom(name) then
		setp(e, "FlipbookLayout", Enum.ParticleFlipbookLayout.Grid4x4)
		setp(e, "FlipbookMode", mode or Enum.ParticleFlipbookMode.OneShot)
		if fps then setp(e, "FlipbookFramerate", NumberRange.new(fps)) end
	end
end

local soundCache = setmetatable({}, { __mode = "k" })
local warnedSound = {}
-- rend un son plus grave et plus doux (aussi utilisé par JackQuest_Client pour le chuchotement des pages)
function M.Tone(s)
	s.PlaybackSpeed = s.PlaybackSpeed * (M.SoundPitch or 1)
	if (M.SoundHighGain or 0) < 0 then
		new("EqualizerSoundEffect", { HighGain = M.SoundHighGain, MidGain = 0, LowGain = 1, Priority = 0 }, s)
	end
	return s
end
function M.Sound(name, parent, volume, pitch)
	local id = M.Sounds[name]
	if type(id) ~= "string" or id == "" then return nil end
	if not id:find("rbxassetid://") then id = "rbxassetid://" .. id end
	local vol = (volume or 0.6) * (M.LoudSounds[name] and 1 or (M.SoundVolume or 1))
	local s = new("Sound", { SoundId = id, Volume = vol, PlaybackSpeed = math.min(pitch or 1, 1) }, parent or workspace.CurrentCamera)
	M.Tone(s)
	s:Play()
	-- 🔎 un son qui ne charge pas (ID faux, ou audio pas autorisé dans CETTE expérience) : on le dit dans l'Output
	if not warnedSound[name] then
		task.delay(4, function()
			local okL, loaded = pcall(function() return s.IsLoaded end)
			if okL and s.Parent and not loaded and not warnedSound[name] then
				warnedSound[name] = true
				warn(("🔇 [SantaCinematics] le son « %s » (%s) ne se charge pas : vérifie l'ID, et dans le Creator Dashboard ▸ "
					.. "l'audio ▸ Permissions, que ton expérience a le droit de l'utiliser"):format(name, id))
			end
		end)
	end
	if not s.Looped then
		s.Ended:Connect(function() s:Destroy() end)
		task.delay(12, function() if s.Parent then s:Destroy() end end)
	end
	soundCache[s] = true
	return s
end

local fxFolder
local function fx()
	if not fxFolder or not fxFolder.Parent then
		fxFolder = new("Folder", { Name = "SantaCinematicFX" }, workspace)
	end
	return fxFolder
end
local function anchorPart(cf, size, props)
	local p = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
		Transparency = 1, Size = size or Vector3.new(0.2, 0.2, 0.2), CFrame = cf, CastShadow = false }, fx())
	for k, v in pairs(props or {}) do p[k] = v end
	return p
end

-- mises à jour image par image (une seule connexion)
local updaters = {}
local updConn
local function every(fn)
	table.insert(updaters, fn)
	if not updConn then
		updConn = RunService.RenderStepped:Connect(function(dt)
			for i = #updaters, 1, -1 do
				local ok, keep = pcall(updaters[i], dt)
				if not ok then warn("[SantaCinematics] " .. tostring(keep)) ; keep = false end
				if keep == false then table.remove(updaters, i) end
			end
		end)
	end
end

-- ════════════════════════════════════════════════════════════════
-- ✨ BRIQUES D'EFFETS
-- ════════════════════════════════════════════════════════════════
local function emitter(parent, props)
	local e = new("ParticleEmitter", {
		Texture = TEX("Spark"), Rate = 0, LightEmission = 1, LightInfluence = 0, ZOffset = 0.5,
		Lifetime = NumberRange.new(0.6, 1.0), Speed = NumberRange.new(4, 8), SpreadAngle = Vector2.new(180, 180),
		Size = nseq({ 0, 0.5 }, { 1, 0 }), Transparency = nseq({ 0, 0 }, { 1, 1 }), Color = seq(C_YE, C_OR),
		Drag = 2, RotSpeed = NumberRange.new(-180, 180), Rotation = NumberRange.new(0, 360),
	}, parent)
	for k, v in pairs(props or {}) do
		if k == "Brightness" or k == "Squash" or k == "Orientation" or k:find("^Shape") or k:find("^Flipbook") then setp(e, k, v)
		else e[k] = v end
	end
	return e
end

-- halo lumineux face caméra qui gonfle puis s'efface
local function glowPop(parent, size, color, dur, peak)
	local bb = new("BillboardGui", { Size = UDim2.fromScale(size, size), LightInfluence = 0, AlwaysOnTop = false,
		MaxDistance = 1000, ClipsDescendants = false }, parent)
	setp(bb, "Brightness", peak or 3)
	local img = new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = TEX("Glow"),
		ImageColor3 = color or C_YE, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }, bb)
	local sc = new("UIScale", { Scale = 0.2 }, img)
	tween(sc, dur * 0.35, { Scale = 1 }, Enum.EasingStyle.Quart)
	task.delay(dur * 0.25, function() if img.Parent then tween(img, dur * 0.75, { ImageTransparency = 1 }) end end)
	task.delay(dur + 0.05, function() bb:Destroy() end)
	return bb
end

-- anneau qui s'ouvre, face caméra
local function ringPop(parent, size, color, dur, thick)
	local bb = new("BillboardGui", { Size = UDim2.fromScale(size, size), LightInfluence = 0, AlwaysOnTop = false,
		MaxDistance = 1000 }, parent)
	setp(bb, "Brightness", 3)
	local img
	if custom("Ring") then
		img = new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = TEX("Ring"),
			ImageColor3 = color or C_YE, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }, bb)
	else
		img = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(0.95, 0.95), AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5) }, bb)
		new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, img)
		local st = new("UIStroke", { Thickness = thick or 6, Color = color or C_YE }, img)
		task.delay(dur * 0.2, function() if st.Parent then tween(st, dur * 0.8, { Transparency = 1, Thickness = 1 }) end end)
	end
	local sc = new("UIScale", { Scale = 0.1 }, img)
	tween(sc, dur, { Scale = 1 }, Enum.EasingStyle.Quart)
	if img:IsA("ImageLabel") then
		task.delay(dur * 0.2, function() if img.Parent then tween(img, dur * 0.8, { ImageTransparency = 1 }) end end)
	end
	task.delay(dur + 0.05, function() bb:Destroy() end)
end

local function lightPulse(parent, color, range, peak, dur)
	local l = new("PointLight", { Color = color, Range = range, Brightness = peak, Shadows = false }, parent)
	tween(l, dur, { Brightness = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(dur + 0.05, function() l:Destroy() end)
	return l
end

-- 💥 éclat magique complet : flash, anneau, étoiles, étincelles filantes, fumée, lumière
function M.Burst(pos, scale, colors)
	scale = scale or 1
	local c1, c2 = (colors and colors[1]) or C_PU, (colors and colors[2]) or C_OR
	local p = anchorPart(CFrame.new(pos))
	local a = new("Attachment", {}, p)
	glowPop(p, 6 * scale, c2, 0.55, 4)
	ringPop(p, 7 * scale, C_LAV, 0.6)
	local burst = emitter(a, { Texture = TEX("Burst4x4"), Size = nseq({ 0, 3.4 * scale }, { 1, 4.4 * scale }),
		Lifetime = NumberRange.new(0.55), Speed = NumberRange.new(0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40),
		Color = seq(C_WH, c1), Transparency = nseq({ 0, 0 }, { 0.7, 0.2 }, { 1, 1 }), Brightness = 3, ZOffset = 1 })
	flip(burst, "Burst4x4", 28)
	burst:Emit(1)
	local stars = emitter(a, { Texture = TEX("Star"), Size = nseq({ 0, 0.9 * scale }, { 0.3, 0.6 * scale }, { 1, 0 }),
		Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(5 * scale, 11 * scale), Drag = 4,
		Color = seq(C_WH, C_YE, c2), Brightness = 4, RotSpeed = NumberRange.new(-90, 90) })
	stars:Emit(q(16))
	local streak = emitter(a, { Texture = TEX("Spark"), Size = nseq({ 0, 0.22 * scale }, { 1, 0 }),
		Lifetime = NumberRange.new(0.35, 0.6), Speed = NumberRange.new(14 * scale, 24 * scale), Drag = 6,
		Color = seq(C_WH, c1), Brightness = 5, Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = nseq({ 0, -1.5 }, { 1, -1.5 }) })
	streak:Emit(q(28))
	local smoke = emitter(a, { Texture = TEX("Smoke4x4"), LightEmission = 0.35, Size = nseq({ 0, 1.6 * scale }, { 1, 3.6 * scale }),
		Lifetime = NumberRange.new(0.9, 1.3), Speed = NumberRange.new(1.5 * scale, 3.5 * scale), Drag = 3,
		Transparency = nseq({ 0, 0.35 }, { 1, 1 }), Color = seq(c1, Color3.fromRGB(70, 20, 30)), Brightness = 1.2, ZOffset = -0.5 })
	flip(smoke, "Smoke4x4", 14)
	smoke:Emit(q(8))
	lightPulse(p, c2, 14 * scale, 8, 0.6)
	task.delay(2, function() p:Destroy() end)
end

-- 🌀 vortex : des particules s'enroulent vers un point (avant l'apparition)
function M.Puff(pos, scale, colors)
	M.Burst(pos, (scale or 1) * 0.7, colors and { C_PU, C_OR } or nil)
end
function M.Sparkle(pos, n, color, speed)
	local p = anchorPart(CFrame.new(pos))
	local e = emitter(new("Attachment", {}, p), { Texture = TEX("Star"), Color = color or seq(C_WH, C_YE, C_OR),
		Speed = NumberRange.new(speed or 4, (speed or 4) * 2), Size = nseq({ 0, 0.5 }, { 1, 0 }), Brightness = 3, Drag = 3 })
	e:Emit(n or 18)
	glowPop(p, 3, C_YE, 0.4, 2)
	task.delay(1.4, function() p:Destroy() end)
end

local Cam = {}
local camBound = false
local CAM_BIND = "SantaCinematicCam"
local camState
local camIgnore = {}

local function camRay(from, to)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = camIgnore
	local d = to - from
	local hit = workspace:Raycast(from, d, params)
	if hit then return hit.Position - d.Unit * 0.8 end
	return to
end

function Cam.start(focusPoint)
	camState = { shot = nil, from = workspace.CurrentCamera.CFrame, fromFov = workspace.CurrentCamera.FieldOfView,
		t0 = os.clock(), blend = 0.01, shake = 0, shakeT = 0, focus = focusPoint, lastCF = workspace.CurrentCamera.CFrame,
		lastFov = workspace.CurrentCamera.FieldOfView, under = workspace.CurrentCamera.CFrame,
		underFov = workspace.CurrentCamera.FieldOfView, char = {} }
	local char = player.Character
	if char then
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") or d:IsA("Decal") then table.insert(camState.char, d) end
		end
	end
	if camBound then return end
	camBound = true
	RunService:BindToRenderStep(CAM_BIND, Enum.RenderPriority.Last.Value + 150, function(dt)
		local st = camState
		if not st then return end
		local cam = workspace.CurrentCamera
		-- ce que la caméra du dialogue voulait cette image (elle tourne juste avant nous)
		st.under, st.underFov = cam.CFrame, cam.FieldOfView
		if not st.shot then return end
		local t = os.clock() - st.t0
		local cf, fov = st.shot(t)
		if st.focus then cf = CFrame.new(camRay(st.focus, cf.Position)) * cf.Rotation end
		local u = smooth(t / st.blend)
		if u < 1 then
			cf = st.from:Lerp(cf, u)
			fov = lerp(st.fromFov, fov, u)
		end
		-- respiration de caméra (jamais figée) + secousses
		local tt = os.clock()
		cf = cf * CFrame.Angles(math.noise(tt * 0.35, 3.1) * 0.006, math.noise(tt * 0.3, 8.2) * 0.008, 0)
		if st.shake > 0 then
			st.shakeT += dt
			local a = st.shake
			cf = cf * CFrame.Angles(math.noise(st.shakeT * 18, 1.3) * a * 0.03, math.noise(st.shakeT * 18, 7.1) * a * 0.03,
				math.noise(st.shakeT * 18, 4.4) * a * 0.015)
			st.shake = math.max(0, st.shake - dt * (st.shakeDecay or 1.6))
		end
		st.lastCF, st.lastFov = cf, fov
		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame = cf
		cam.FieldOfView = fov
		-- (ton perso est caché par le dialogue pendant toute la scène)
	end)
end
function Cam.shot(fn, blend)
	local st = camState
	st.from, st.fromFov = st.lastCF, st.lastFov
	st.shot, st.t0, st.blend = fn, os.clock(), math.max(blend or 0.6, 0.01)
end
function Cam.home(blend)
	Cam.shot(function() return camState.under, camState.underFov end, blend)
end
function Cam.shake(amount, decay)
	camState.shake = math.max(camState.shake, amount)
	camState.shakeDecay = decay or 1.6
end
function Cam.stop()
	if camBound then
		camBound = false
		pcall(function() RunService:UnbindFromRenderStep(CAM_BIND) end)
	end
	camState = nil
end
local function firework(pos, color, k)
	k = k or 1
	local p = anchorPart(CFrame.new(pos))
	local a = new("Attachment", {}, p)
	local core = emitter(a, { Texture = TEX("Burst4x4"), Size = nseq({ 0, 60 * k }, { 1, 90 * k }), Lifetime = NumberRange.new(0.9),
		Speed = NumberRange.new(0), Color = seq(C_WH, color), Transparency = nseq({ 0, 0 }, { 0.7, 0.3 }, { 1, 1 }), Brightness = 3 })
	flip(core, "Burst4x4", 18)
	core:Emit(1)
	local e = emitter(a, { Texture = TEX("Star"), Speed = NumberRange.new(40 * k, 60 * k), Drag = 2.4, Acceleration = Vector3.new(0, -14 * k, 0),
		Lifetime = NumberRange.new(1.3, 2.0), Size = nseq({ 0, 3.2 * k }, { 0.6, 2.0 * k }, { 1, 0 }),
		Color = seq(C_WH, color, color), Transparency = nseq({ 0, 0 }, { 0.8, 0.2 }, { 1, 1 }), Brightness = 4 })
	e:Emit(q(70))
	local trail = emitter(a, { Texture = TEX("Spark"), Speed = NumberRange.new(24 * k, 36 * k), Drag = 1.8, Acceleration = Vector3.new(0, -20 * k, 0),
		Lifetime = NumberRange.new(1.6, 2.4), Size = nseq({ 0, 1.0 * k }, { 1, 0 }), Color = seq(C_YE, color), Brightness = 3,
		Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = nseq({ 0, -2 }, { 1, -2 }) })
	trail:Emit(q(36))
	local twinkle = emitter(a, { Texture = TEX("Spark"), Speed = NumberRange.new(30 * k, 45 * k), Drag = 2, Acceleration = Vector3.new(0, -9 * k, 0),
		Lifetime = NumberRange.new(2.0, 2.8), Size = nseq({ 0, 0 }, { 0.5, 1.2 * k }, { 0.55, 0 }, { 0.6, 1.2 * k }, { 0.65, 0 }, { 0.7, 1.0 * k }, { 1, 0 }),
		Color = seq(C_WH), Brightness = 4 })
	twinkle:Emit(q(24))
	local l = new("PointLight", { Color = color, Range = 60 * k, Brightness = 2, Shadows = false }, p)
	tween(l, 1.0, { Brightness = 0 })
	M.Sound("Firework", p, 0.5, 0.9 + math.random() * 0.3)
	task.delay(3, function() p:Destroy() end)
end

-- ════════════════════════════════════════════════════════════════
-- 🎄 TROUVER LE SAPIN À CÔTÉ DE SANTA
-- ════════════════════════════════════════════════════════════════
local function santaRootOf(m) return m and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart) end
local treeCache = setmetatable({}, { __mode = "k" })

-- renvoie { base = Vector3 (centre au sol), h = hauteur, r = rayon au pied, parts = {…} } ou nil
function M.FindTree(santa, cfg)
	local sr = santaRootOf(santa)
	if not sr then return nil end
	local hit = treeCache[santa]
	if hit and hit.anchor and hit.anchor.Parent then return hit end
	cfg = cfg or {}
	local maxD = tonumber(cfg.MaxDistance) or 220
	local minH = tonumber(cfg.MinHeight) or M.Lights.MinHeight
	local sp = sr.Position
	local anchor, anchorH
	-- 1) tag « SantaTree » (CollectionService) : le plus proche
	local bestD = maxD
	for _, o in ipairs(CollectionService:GetTagged("SantaTree")) do
		if o:IsDescendantOf(workspace) then
			local p = o:IsA("Model") and o:GetPivot().Position or (o:IsA("BasePart") and o.Position)
			if p and (p - sp).Magnitude < bestD then bestD, anchor = (p - sp).Magnitude, o end
		end
	end
	local parts = {}
	if anchor then
		if anchor:IsA("BasePart") then table.insert(parts, anchor) end
		for _, d in ipairs(anchor:GetDescendants()) do if d:IsA("BasePart") then table.insert(parts, d) end end
	else
		-- 2) par le nom : le plus grand objet « sapin » autour de Santa
		local names = {}
		for _, n in ipairs(cfg.Names or { "Christmas_Tree", "Christmas Tree", "ChristmasTree", "PineTree" }) do
			table.insert(names, string.lower(n))
		end
		local op = OverlapParams.new()
		op.FilterType = Enum.RaycastFilterType.Exclude
		op.FilterDescendantsInstances = { santa, player.Character }
		local okQ, found = pcall(function() return workspace:GetPartBoundsInRadius(sp, maxD, op) end)
		if not okQ then return nil end
		local cands = {}
		for _, p in ipairs(found) do
			local function match(s)
				s = string.lower(s)
				for _, n in ipairs(names) do if s:find(n, 1, true) then return true end end
				return false
			end
			local par = p.Parent
			if match(p.Name) or (par and par ~= workspace and match(par.Name)) then
				table.insert(cands, p)
				local h = p.ExtentsSize.Y
				if h >= minH * 0.5 and (not anchorH or h > anchorH) then anchor, anchorH = p, h end
			end
		end
		if not anchor then return nil end
		-- le sapin = les morceaux « sapin » autour de l'axe du plus grand
		local ax = anchor.Position
		local reach = math.max(anchor.ExtentsSize.X, anchor.ExtentsSize.Z) / 2 + 4
		for _, p in ipairs(cands) do
			local d = (p.Position - ax) * Vector3.new(1, 0, 1)
			if d.Magnitude <= reach then table.insert(parts, p) end
		end
	end
	if #parts == 0 then return nil end
	local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, p in ipairs(parts) do
		local h = p.ExtentsSize / 2
		lo = lo:Min(p.Position - h)
		hi = hi:Max(p.Position + h)
	end
	local height = hi.Y - lo.Y
	if height < minH then return nil end
	local c = (lo + hi) / 2
	local axis = (anchor:IsA("BasePart") and anchor.Position) or c
	local tree = {
		base = Vector3.new(axis.X, lo.Y, axis.Z), h = height,
		r = math.max(1.5, math.min(hi.X - lo.X, hi.Z - lo.Z) / 2),
		parts = parts, anchor = anchor,
	}
	treeCache[santa] = tree
	return tree
end

-- ── les ampoules : une spirale qui monte, collée au feuillage (rayon jusqu'à la surface du sapin) ──
local litFolder
local lit = setmetatable({}, { __mode = "k" })       -- [ancre du sapin] = { bulbs, star, lights }
local function litRoot()
	if not litFolder or not litFolder.Parent then litFolder = new("Folder", { Name = "SantaTreeLights" }, workspace) end
	return litFolder
end

local function bulbSpots(tree)
	local L = M.Lights
	local n = LOW_END and math.floor(L.Count * 0.6) or L.Count
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = tree.parts
	local out = {}
	for k = 1, n do
		local u = (k - 0.5) / n
		local y = tree.base.Y + tree.h * (0.1 + 0.82 * u)
		local a = u * L.Turns * math.pi * 2
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local cone = tree.r * (1 - u * 0.92) + 0.3                 -- forme de cône (secours)
		local axis = Vector3.new(tree.base.X, y, tree.base.Z)
		local from = axis + dir * (tree.r * 1.6 + 4)
		local hit = workspace:Raycast(from, axis - from, rp)
		local dist = cone
		if hit then dist = math.min((hit.Position - axis).Magnitude + 0.15, cone * 1.08) end
		table.insert(out, { p = axis + dir * dist, n = dir, u = u })
	end
	return out
end

local function makeBulb(spot, col, size, parent)
	local b = new("Part", { Name = "Bulb", Shape = Enum.PartType.Ball, Size = Vector3.new(size, size, size), Color = col,
		Material = Enum.Material.Neon, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
		CFrame = CFrame.new(spot.p) }, parent)
	return b
end

local function makeStar(top, size, parent)
	local p = new("Part", { Name = "TreeStar", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
		Transparency = 1, Size = Vector3.new(0.4, 0.4, 0.4), CFrame = CFrame.new(top), CastShadow = false }, parent)
	local bb = new("BillboardGui", { Size = UDim2.fromScale(size, size), LightInfluence = 0, AlwaysOnTop = false, MaxDistance = 2000 }, p)
	setp(bb, "Brightness", 3)
	local glow = new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(2.2, 2.2), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Image = TEX("Glow"), ImageColor3 = C_YE, ImageTransparency = 0.35 }, bb)
	local star = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "★", TextScaled = true,
		Font = Enum.Font.GothamBlack, TextColor3 = Color3.fromRGB(255, 226, 90) }, bb)
	new("UIStroke", { Color = Color3.fromRGB(255, 255, 220), Thickness = 2, Transparency = 0.3 }, star)
	new("PointLight", { Color = Color3.fromRGB(255, 220, 120), Range = math.clamp(size * 3, 12, 40), Brightness = 2.5, Shadows = false }, p)
	-- la lueur respire (une Tween qui se répète : aucune boucle de script)
	TweenService:Create(glow, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ ImageTransparency = 0.65, Size = UDim2.fromScale(2.6, 2.6) }):Play()
	return p, bb
end

-- 🎄 le sapin illuminé, tout de suite (pas de scène) — appelé par SantaQuest_Client quand la quête est déjà finie
function M.LightTree(santa, cfg, instant)
	local tree = M.FindTree(santa, cfg)
	if not tree then return nil end
	if lit[tree.anchor] then return lit[tree.anchor], tree end
	local L = M.Lights
	local folder = new("Model", { Name = "Tree_" .. tostring(tree.anchor.Name) }, litRoot())
	local size = L.Size * math.clamp(tree.h / 40, 1, 2.2)
	local rec = { folder = folder, bulbs = {}, tree = tree }
	for k, spot in ipairs(bulbSpots(tree)) do
		local col = L.Colors[(k - 1) % #L.Colors + 1]
		local b = makeBulb(spot, col, size, folder)
		table.insert(rec.bulbs, b)
		if instant ~= false and math.random() < L.Twinkle then
			TweenService:Create(b, TweenInfo.new(0.6 + math.random() * 0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true,
				math.random() * 1.5), { Transparency = 0.6 }):Play()
		end
	end
	local nl = LOW_END and math.ceil(L.Glow / 2) or L.Glow
	for k = 1, nl do
		local u = (k - 0.5) / nl
		local a = u * math.pi * 2 * 2.3
		local pos = tree.base + Vector3.new(math.cos(a) * tree.r * (1 - u) * 0.8, tree.h * (0.12 + 0.78 * u), math.sin(a) * tree.r * (1 - u) * 0.8)
		local holder = new("Part", { Name = "Glow", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
			Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(pos), CastShadow = false }, folder)
		new("PointLight", { Color = L.Colors[(k - 1) % #L.Colors + 1], Range = math.clamp(tree.r * 1.4, 8, 24), Brightness = 1.4,
			Shadows = false }, holder)
	end
	rec.star = makeStar(tree.base + Vector3.new(0, tree.h + size * 1.5, 0), math.clamp(tree.h * 0.1, 3, 9), folder)
	lit[tree.anchor] = rec
	return rec, tree
end

-- ════════════════════════════════════════════════════════════════
-- 🎬 LA SCÈNE « TreeLights » : caméra sur le sapin, les guirlandes s'allument en spirale, l'étoile, les feux d'artifice
-- ════════════════════════════════════════════════════════════════
local running = nil

-- tout allumé d'un coup (fin de scène, ou scène coupée en plein milieu : le sapin ne reste jamais éteint)
local function revealTree(rec)
	if not rec or not rec.folder or not rec.folder.Parent then return end
	for _, b in ipairs(rec.bulbs) do if b.Parent and b.Transparency >= 0.99 then b.Transparency = 0 end end
	for _, d in ipairs(rec.folder:GetDescendants()) do
		if d:IsA("PointLight") or d:IsA("BillboardGui") then d.Enabled = true end
	end
end

local function playTreeLights(ctx)
	if running then return end
	local santa = ctx.model
	local sr = santaRootOf(santa)
	if not sr then return end
	local abort = false
	local run = { abort = function() abort = true end }
	running = run
	camIgnore = { santa, fx(), litRoot() }
	if player.Character then table.insert(camIgnore, player.Character) end
	local t0 = os.clock()
	local function T() return os.clock() - t0 end
	local function waitUntil(t)
		while T() < t and not abort do task.wait() end
		return not abort
	end

	local cfg = ctx.tree
	local already = false
	do
		local tr = M.FindTree(santa, cfg)
		already = tr ~= nil and lit[tr.anchor] ~= nil
	end
	local rec, tree = M.LightTree(santa, cfg, false)
	run.rec = rec
	if not tree then
		-- pas de sapin trouvé : feux d'artifice au-dessus de Santa, et c'est tout
		local top = sr.Position + Vector3.new(0, 14, 0)
		M.Sound("Celebrate", sr, 0.6)
		for k = 1, 5 do
			task.delay((k - 1) * 0.45, function()
				firework(top + Vector3.new(math.random(-14, 14), math.random(0, 10), math.random(-14, 14)),
					M.Lights.Colors[math.random(1, #M.Lights.Colors)], 0.35)
			end)
		end
		waitUntil(3.2)
		if running == run then running = nil end
		return
	end

	-- 👀 repère de la scène : on regarde le sapin depuis le côté de Santa
	local mid = tree.base + Vector3.new(0, tree.h * 0.5, 0)
	local toSanta = (sr.Position - tree.base) * Vector3.new(1, 0, 1)
	if toSanta.Magnitude < 1 then toSanta = Vector3.new(0, 0, 1) end
	toSanta = toSanta.Unit
	local dist = math.max(tree.h * 1.05, tree.r * 3.2) + 6
	local function orbit(a, d, y)
		local dir = (CFrame.Angles(0, a, 0) * CFrame.new(toSanta)).Position
		return tree.base + dir * d + Vector3.new(0, y, 0)
	end
	Cam.start(mid)

	-- les ampoules (et l'étoile) sont là mais éteintes : elles s'allument une à une
	local bulbs = rec.bulbs
	if not already then
		for _, b in ipairs(bulbs) do b.Transparency = 1 end
		for _, d in ipairs(rec.folder:GetDescendants()) do
			if d:IsA("PointLight") then d.Enabled = false end
			if d:IsA("BillboardGui") then d.Enabled = false end
		end
	end

	-- PLAN 1 (0 → 2,2) : plan large, on s'approche doucement du sapin éteint
	Cam.shot(function(t)
		local k = smooth(t / 2.2)
		local eye = orbit(math.rad(lerp(-18, -10, k)), lerp(dist * 1.25, dist, k), lerp(tree.h * 0.25, tree.h * 0.35, k))
		return CFrame.lookAt(eye, mid + Vector3.new(0, tree.h * 0.05, 0)), lerp(60, 52, k)
	end, 1.0)
	M.Sound("Charge", sr, 0.5)
	if not waitUntil(1.4) then return end

	-- PLAN 2 (1,4 → 5) : les guirlandes s'allument en spirale de bas en haut, la caméra monte avec elles
	if not already then
		local n = #bulbs
		local dur = 3.2
		for k, b in ipairs(bulbs) do
			task.delay(1.4 + dur * (k - 1) / math.max(1, n) - T(), function()
				if abort or not b.Parent then return end
				b.Transparency = 0
				local s0 = b.Size
				b.Size = s0 * 2.2
				tween(b, 0.35, { Size = s0 }, Enum.EasingStyle.Back)
				if k % 6 == 0 then
					M.Sound("Twinkle", nil, 0.35, 0.9 + (k / n) * 0.5)
					M.Sparkle(b.Position, 5, seq(C_WH, b.Color), 3)
				end
			end)
		end
	end
	Cam.shot(function(t)
		local k = smooth(t / 3.6)
		local eye = orbit(math.rad(lerp(-10, 14, k)), dist * lerp(1, 0.92, k), lerp(tree.h * 0.2, tree.h * 0.75, k))
		local look = tree.base + Vector3.new(0, lerp(tree.h * 0.25, tree.h * 0.8, k), 0)
		return CFrame.lookAt(eye, look), lerp(52, 48, k)
	end, 0.8)
	if not waitUntil(4.9) then return end

	-- PLAN 3 (4,9) : l'ÉTOILE s'allume en haut — boum doré, la caméra recule pour tout montrer
	local top = tree.base + Vector3.new(0, tree.h + 1, 0)
	for _, d in ipairs(rec.folder:GetDescendants()) do
		if d:IsA("PointLight") then d.Enabled = true end
		if d:IsA("BillboardGui") then d.Enabled = true end
	end
	M.Burst(top, math.clamp(tree.h / 25, 1, 2.6), { C_OR, C_PU })
	M.Sound("Cast", nil, 0.6)
	Cam.shake(0.45, 1.4)
	for _, b in ipairs(bulbs) do
		b.Transparency = 0
		if math.random() < M.Lights.Twinkle then
			TweenService:Create(b, TweenInfo.new(0.6 + math.random() * 0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true,
				math.random() * 1.5), { Transparency = 0.6 }):Play()
		end
	end
	Cam.shot(function(t)
		local k = smooth(t / 3.8)
		local eye = orbit(math.rad(lerp(14, 26, k)), dist * lerp(0.95, 1.3, k), lerp(tree.h * 0.6, tree.h * 0.45, k))
		return CFrame.lookAt(eye, mid + Vector3.new(0, tree.h * 0.12, 0)), lerp(50, 58, k)
	end, 1.2)
	if not waitUntil(5.5) then return end

	-- 🎆 feux d'artifice autour du sommet
	M.Sound("Celebrate", nil, 0.6)
	local kf = math.clamp(tree.h / 60, 0.3, 1)
	for k = 1, (LOW_END and 4 or 7) do
		task.delay((k - 1) * 0.42, function()
			if abort then return end
			local a = math.random() * math.pi * 2
			local r = tree.r * (1.5 + math.random())
			firework(top + Vector3.new(math.cos(a) * r, tree.h * (0.15 + math.random() * 0.35), math.sin(a) * r),
				M.Lights.Colors[math.random(1, #M.Lights.Colors)], kf)
		end)
	end
	if not waitUntil(9.2) then return end

	revealTree(rec)
	-- FIN : retour en douceur à la caméra du dialogue (le sapin RESTE illuminé)
	Cam.home(1.1)
	waitUntil(T() + 1.1)
	Cam.stop()
	if running == run then running = nil end
end

function M.Play(name, ctx)
	if name == "TreeLights" then return playTreeLights(ctx) end
end

-- Fin de la discussion (ou abandon) : la caméra est rendue, les effets passagers partent (les guirlandes restent)
function M.Cleanup(now)
	local run = running
	running = nil
	if run then run.abort() ; revealTree(run.rec) end
	Cam.stop()
	if fxFolder then
		local f = fxFolder
		fxFolder = nil
		task.delay(now and 0.1 or 2.5, function() f:Destroy() end)
	end
	for s in pairs(soundCache) do if s.Parent and s.Looped then s:Destroy() end end
end

function M.IsRunning() return running ~= nil end

-- (le dialogue de Jack demande aussi ces fonctions : Santa ne tient pas de livre)
function M.IsHolding() return false end
function M.HoldTalk() end
function M.PortraitHold() end
function M.PrepareBook() end

return M
