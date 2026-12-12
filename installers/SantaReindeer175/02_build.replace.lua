local onPrompt  -- fwd

-- [SantaReindeer175] 🦌 anim de repos de ton vrai renne : on pose ses os (Bone.Transform) à partir de
--   ReplicatedStorage ▸ ReindeerIdleAnim (l'anim du fichier GLB). Pas d'animation à uploader.
--   Calculée UNE fois au 1er renne, puis jouée seulement par les rennes proches (AnimRadius).
local ANIM = nil
do
	local mod = ReplicatedStorage:FindFirstChild("ReindeerIdleAnim")
	if mod and mod:IsA("ModuleScript") then
		local ok, a = pcall(require, mod)
		if ok and type(a) == "table" and type(a.Rest) == "table" and type(a.Frames) == "table" then ANIM = a end
	end
end
local function boneKey(n)
	local s = string.lower(n)
	s = string.gsub(s, "_armature", "")
	s = string.gsub(s, "[^%w]", "")
	return s
end
local animCache = nil      -- { n, fps, keys = { [clé] = {CFrame…} }, frame = CFrame (repère du renne dans son pivot) } ou false
local function buildAnimCache(m)
	if animCache ~= nil then return animCache end
	animCache = false
	if not ANIM then return false end
	local restG, framesG = {}, {}
	for name, p in pairs(ANIM.Rest) do restG[boneKey(name)] = Vector3.new(p[1], p[2], p[3]) end
	for name, fr in pairs(ANIM.Frames) do framesG[boneKey(name)] = fr end
	local piv = m:GetPivot()
	local list, seen = {}, {}
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("Bone") then
			local k = boneKey(d.Name)
			if restG[k] and not seen[k] then
				seen[k] = true
				table.insert(list, { k = k, bone = d, rest = piv:ToObjectSpace(d.WorldCFrame) })
			end
		end
	end
	if #list < 3 then warn("[SantaQuest] renne : os introuvables (anim de repos désactivée)") return false end
	-- le fichier et le jeu ne sont pas dans le même repère (taille, rotation) : on le retrouve avec 3 os
	local A = list[1]
	local B, bd = nil, -1
	for _, e in ipairs(list) do
		local d = (e.rest.Position - A.rest.Position).Magnitude
		if d > bd then B, bd = e, d end
	end
	local ab = (B.rest.Position - A.rest.Position).Unit
	local C, cd = nil, -1
	for _, e in ipairs(list) do
		local v = e.rest.Position - A.rest.Position
		local d = (v - ab * v:Dot(ab)).Magnitude
		if d > cd then C, cd = e, d end
	end
	if bd < 1e-3 or cd < 1e-3 then return false end
	local function frameOf(pa, pb, pc)
		local x = (pb - pa).Unit
		local z = x:Cross(pc - pa).Unit
		local y = z:Cross(x)
		return CFrame.fromMatrix(Vector3.zero, x, y, z)
	end
	local gA, gB, gC = restG[A.k], restG[B.k], restG[C.k]
	local rot = frameOf(A.rest.Position, B.rest.Position, C.rest.Position) * frameOf(gA, gB, gC):Inverse()
	local s = bd / (gB - gA).Magnitude
	local off = A.rest.Position - rot:VectorToWorldSpace(gA) * s
	local M = CFrame.new(off) * rot
	for _, e in ipairs(list) do       -- vérif : tous les os doivent tomber au bon endroit
		local p = M:PointToWorldSpace(restG[e.k] * s)
		if (p - e.rest.Position).Magnitude > bd * 0.05 then
			warn("[SantaQuest] renne : squelette différent du fichier (anim de repos désactivée)")
			return false
		end
	end
	local n = ANIM.Count or 40
	local Minv = M:Inverse()
	local D = {}                       -- [clé][i] = déplacement de l'os depuis le repos (repère du jeu)
	for k, fr in pairs(framesG) do
		local t = {}
		for i = 1, n do
			local f = fr[i]
			t[i] = M * CFrame.new(f[5] * s, f[6] * s, f[7] * s, f[1], f[2], f[3], f[4]) * Minv
		end
		D[k] = t
	end
	local keys = {}
	for _, e in ipairs(list) do
		local par = e.bone.Parent
		local pk = (par and par:IsA("Bone")) and boneKey(par.Name) or nil
		local Db, Dp = D[e.k], pk and D[pk] or nil
		if Db or Dp then
			local t, R, Rinv = {}, e.rest, e.rest:Inverse()
			for i = 1, n do
				local db = Db and Db[i] or CFrame.identity
				local dp = Dp and Dp[i] or CFrame.identity
				t[i] = Rinv * dp:Inverse() * db * R
			end
			keys[e.k] = t
		end
	end
	animCache = { n = n, fps = ANIM.Fps or 24, keys = keys, frame = rot }
	return animCache
end
local function poseDeer(rec, time)
	local c = animCache
	if not (c and rec.bones) then return end
	local x = (time * c.fps) % c.n
	local f0 = math.floor(x)
	local u = x - f0
	local f1 = (f0 + 1) % c.n
	for _, b in ipairs(rec.bones) do
		b[1].Transform = b[2][f0 + 1]:Lerp(b[2][f1 + 1], u)
	end
end
-- boîte des pièces visibles (le bas = les sabots)
local function visBounds(m)
	local lo, hi
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") and d.Transparency < 1 and d.Name ~= "DeerFx" then
			local cf, h = d.CFrame, d.Size / 2
			for _, sx in ipairs({ -1, 1 }) do for _, sy in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
				local p = cf:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz))
				lo = lo and lo:Min(p) or p
				hi = hi and hi:Max(p) or p
			end end end
		end
	end
	if not lo then return nil end
	return { lo = lo, hi = hi, size = hi - lo, c = (lo + hi) / 2 }
end
local function groundY(pos, m)
	local params = RaycastParams.new()
	local ex = { world(), m }
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(ex, p.Character) end end
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ex
	params.RespectCanCollide = true
	local hit = workspace:Raycast(pos + Vector3.new(0, 2.5, 0), Vector3.new(0, -8.5, 0), params)
	return hit and hit.Position.Y or nil
end

local function buildDeer(i, cf)
	local tpl = ASSETS and ASSETS:FindFirstChild("Reindeer")
	local m = anchorAll(tpl and tpl:Clone() or fallbackDeer())
	m.Name = "Reindeer" .. i
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("Humanoid") then d:Destroy() end     -- (un import « rig » peut en avoir un : nom flottant, physique)
	end
	local real = m:FindFirstChildWhichIsA("Bone", true) ~= nil
	-- 📏 taille : ton renne fait DeerHeight studs (bois compris)
	local k = UI.DeerScale
	if real and UI.DeerHeight > 0 then
		local b0 = visBounds(m)
		if b0 and b0.size.Y > 0.05 then k *= UI.DeerHeight / b0.size.Y end
	end
	if math.abs(k - 1) > 1e-3 then pcall(function() m:ScaleTo(m:GetScale() * k) end) end
	m:PivotTo(cf)
	m.Parent = world()
	-- 🎬 anim de repos (os du 1er renne → table partagée par tous)
	local cache = real and buildAnimCache(m) or nil
	-- 🧭 il regarde du côté de la cachette (devant = -Z de la Part) ; DeerYaw pour corriger à la main
	local rot = cf.Rotation * CFrame.Angles(0, math.rad(UI.DeerYaw), 0)
	if cache then rot = cf.Rotation * CFrame.Angles(0, math.pi + math.rad(UI.DeerYaw), 0) * cache.frame:Inverse() end
	m:PivotTo(CFrame.new(cf.Position) * rot)
	-- 🦶 pattes au sol : le bas des sabots sur le sol sous la cachette, centré sur elle
	local b = visBounds(m) or { lo = cf.Position, size = Vector3.new(2, 5, 3), c = cf.Position + Vector3.new(0, 2.5, 0) }
	local gy = UI.SnapToGround and groundY(cf.Position, m) or nil
	local base = CFrame.new(cf.X, gy or cf.Y, cf.Z) * cf.Rotation
	local feet = Vector3.new(b.c.X, b.lo.Y, b.c.Z)
	m:PivotTo(m:GetPivot() + (base.Position - feet))
	local size = b.size
	local rec = { i = i, model = m, base = base, cur = base, off = base:ToObjectSpace(m:GetPivot()), state = "idle",
		t = math.random() * 10, animT = math.random() * 2, outline = 0, size = size }
	if cache then
		rec.bones = {}
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("Bone") and cache.keys[boneKey(d.Name)] then table.insert(rec.bones, { d, cache.keys[boneKey(d.Name)] }) end
		end
		poseDeer(rec, rec.animT)
	end
	local mid = new("Part", { Name = "DeerFx", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1,
		Size = Vector3.new(size.X, size.Y * 0.8, size.Z), CFrame = base * CFrame.new(0, size.Y / 2, 0), CastShadow = false }, m)
	rec.mid = mid
	rec.light = new("PointLight", { Color = Color3.fromRGB(255, 226, 170), Range = UI.LightRange, Brightness = UI.LightBrightness,
		Shadows = false }, mid)
	rec.stars = new("ParticleEmitter", { Texture = FX.Tex("Star"), Rate = UI.Stars, LightEmission = 1, LightInfluence = 0,
		Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(0.1, 0.4), SpreadAngle = Vector2.new(180, 180),
		Size = nseq({ 0, 0 }, { 0.4, 0.2 }, { 1, 0 }), Color = seq(Color3.new(1, 1, 1), C_GOLD), ZOffset = 0.4 }, mid)
	pcall(function() rec.stars.Brightness = 2.5 end)
	pcall(function() rec.stars.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume end)
	-- ⚫ contour noir (toujours) ; la lueur chaude (Fill) s'allume quand tu t'approches
	rec.hl = new("Highlight", { Name = "DeerOutline", Adornee = m, FillColor = UI.NearGlow, FillTransparency = 1,
		OutlineColor = UI.OutlineColor, OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.Occluded, Enabled = true }, m)
	rec.prompt = new("ProximityPrompt", { Name = "BringHome", ActionText = UI.PromptAction, ObjectText = UI.PromptObject,
		HoldDuration = UI.PromptHold, MaxActivationDistance = UI.PromptDistance, RequiresLineOfSight = false,
		KeyboardKeyCode = Enum.KeyCode.E, Style = Enum.ProximityPromptStyle.Default, Enabled = true }, mid)
	rec.prompt.Triggered:Connect(function() onPrompt(rec) end)
	rec.parts = {}
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then rec.parts[d] = d.Transparency end end
	return rec
end