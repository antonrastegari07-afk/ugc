--[[
	PersonalEffects  (LocalScript)   [SettingsPlus v2]
	Emplacement : StarterPlayer > StarterPlayerScripts > PersonalEffects

	❄️ / 🍂 Effets qui tombent autour de TOI tout le long de l'obby
	(Settings > Display > Falling Effects + Effect Amount en %). Toi seul les vois.

	• Mêmes particules que sur les îles de début / fin (texture, couleur, taille, rotation, vent).
	• Les particules restent dans le monde et tombent TOUT DROIT (elles ne suivent pas le joueur).
	• v2 : elles apparaissent DANS tout un volume autour de toi (pas seulement au-dessus de ta tête),
	  surtout DEVANT toi, dans le sens où tu cours : quand tu arrives, il neige déjà.
	  Le volume grandit quand tu dézoomes (plus de bord visible) et se remplit d'un coup après
	  une téléportation (checkpoint, respawn).
	• Coupé près des îles qui ont déjà leurs particules (pas de doublon) et quand tu es mort.
	• Optimisé : 1 pièce invisible locale, déplacée 10 fois / s (5 en Low), vérifications 2 fois / s.
	  Performance « Low » (ou Particles désactivé) : mode léger, petit volume et ~3 fois moins de particules.
]]

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")

local player = Players.LocalPlayer
local KEY, AMOUNT_KEY = "SettingFollowFX", "SettingFollowFXAmount"

local FX = {
	[1] = { -- ❄️ neige (île de fin de Noël)
		texture = "rbxassetid://137831468", color = Color3.new(1, 0.95, 0.97), light = 1, rate = 45,
	},
	[2] = { -- 🍂 feuilles (île Halloween)
		texture = "rbxassetid://6475162564", color = Color3.new(0.816, 0.251, 0), light = 0.6, rate = 30,
	},
}
-- Textures des particules des îles (pour couper près d'elles)
local ISLAND_TEX = { ["137831468"] = true, ["6475162564"] = true }

local CFG = {
	BOX      = Vector3.new(100, 60, 150),   -- largeur, hauteur, profondeur (dans le sens de la course)
	LITE_BOX = Vector3.new(70, 42, 105),    -- mode léger (Low)
	UP       = 14,     -- centre du volume au-dessus de toi (il descend jusqu'à tes pieds)
	AHEAD    = 24,     -- le volume est décalé devant toi
	LEAD     = 3,      -- + 3 secondes de course d'avance
	LEAD_MAX = 60,
	UPWIND   = -8,     -- le vent pousse vers +X
	LIFE     = NumberRange.new(9, 11),
	MAX_RATE = 140,
	ISLAND_MARGIN = 30,
}

local S = { part = nil, em = nil, kind = 0, islands = setmetatable({}, { __mode = "k" }), near = false,
	lite = false, scale = 1, rate = 0, last = nil }

---------------------------------------------------------------------
-- 🏝️ Pièces à particules des îles (repérées par la texture de leur émetteur)
---------------------------------------------------------------------
local function texId(em)
	local ok, t = pcall(function() return em.Texture end)
	return ok and type(t) == "string" and t:match("(%d+)%s*$") or nil
end
local function noteEmitter(d)
	if not d:IsA("ParticleEmitter") then return end
	if S.part and d.Parent == S.part then return end
	local id = texId(d)
	local p = d.Parent
	if id and ISLAND_TEX[id] and p and p:IsA("BasePart") then S.islands[p] = true end
end
task.spawn(function()   -- un seul passage au démarrage, étalé pour ne pas figer l'écran
	local n = 0
	for _, d in ipairs(workspace:GetDescendants()) do
		if d.ClassName == "ParticleEmitter" then noteEmitter(d) end
		n += 1
		if n % 3000 == 0 then task.wait() end
	end
end)
workspace.DescendantAdded:Connect(function(d)
	if d.ClassName == "ParticleEmitter" then task.defer(noteEmitter, d) end
end)

local function nearIsland(pos)
	for p in pairs(S.islands) do
		if p.Parent and p:IsDescendantOf(workspace) then
			local lp = p.CFrame:PointToObjectSpace(pos)
			local sz = p.Size
			if math.abs(lp.X) < sz.X / 2 + CFG.ISLAND_MARGIN and math.abs(lp.Z) < sz.Z / 2 + CFG.ISLAND_MARGIN
				and lp.Y < 15 and lp.Y > -250 then
				return true
			end
		else
			S.islands[p] = nil
		end
	end
	return false
end

---------------------------------------------------------------------
-- ⚙️ Réglages du joueur
---------------------------------------------------------------------
local function isLite()
	return player:GetAttribute("SettingPerfPreset") == 2
		or player:GetAttribute("SettingPerfMode") == true
		or player:GetAttribute("SettingPerfParticles") == false
end
local function amount()
	return math.clamp(tonumber(player:GetAttribute(AMOUNT_KEY)) or 100, 10, 200) / 100
end

-- Taille du volume + nombre de particules (même densité quel que soit le zoom)
local function applyLook()
	if not S.em then return end
	local def = FX[S.kind]
	local box = (S.lite and CFG.LITE_BOX or CFG.BOX) * S.scale
	if S.part.Size ~= box then S.part.Size = box end
	local r = def.rate * amount() * S.scale * S.scale
	if UIS.TouchEnabled then r *= 0.6 end      -- 📱 un peu moins sur mobile
	if S.lite then r *= 0.35 end               -- 🐢 Low : mode léger
	r = math.clamp(math.floor(r + 0.5), 1, CFG.MAX_RATE)
	S.rate = r
	if S.em.Rate ~= r then S.em.Rate = r end
end

---------------------------------------------------------------------
-- ✨ L'émetteur local
---------------------------------------------------------------------
local function destroy()
	if S.part then S.part:Destroy() end
	S.part, S.em, S.kind, S.last = nil, nil, 0, nil
end

local function build(kind)
	destroy()
	local def = FX[kind]
	if not def then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	local part = Instance.new("Part")
	part.Name = "_PersonalEffects"
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
	part.CastShadow, part.Transparency = false, 1
	part.Size = CFG.BOX
	local em = Instance.new("ParticleEmitter")
	em.Texture = def.texture
	em.Color = ColorSequence.new(def.color)
	em.LightEmission, em.LightInfluence, em.Brightness = def.light, 1, 1
	em.Size = NumberSequence.new(0.3)
	em.Transparency = NumberSequence.new({   -- apparaît en douceur (pas de « pop »)
		NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.402, 0), NumberSequenceKeypoint.new(1, 1),
	})
	em.Lifetime = CFG.LIFE
	em.Speed = NumberRange.new(0.5)
	em.Acceleration = Vector3.new(2, -3, 0)
	em.Drag = 1
	em.SpreadAngle = Vector2.new(100, -100)
	em.Rotation = NumberRange.new(-360, 360)
	em.RotSpeed = NumberRange.new(-50, 50)
	em.EmissionDirection = Enum.NormalId.Bottom
	em.Shape = Enum.ParticleEmitterShape.Box            -- 📦 apparaissent DANS tout le volume
	em.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	em.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	em.LockedToPart = false          -- 🌍 les particules restent dans le monde : elles tombent tout droit
	em.VelocityInheritance = 0
	em.Rate = 1
	em.Parent = part
	part.Parent = cam                -- Camera = 100 % local
	S.part, S.em, S.kind = part, em, kind
	S.lite = isLite()
	applyLook()
end

local function wanted()
	local k = tonumber(player:GetAttribute(KEY)) or 0
	return FX[k] and k or 0
end

local function refresh()
	local k = wanted()
	if k == 0 then destroy() return end
	if k ~= S.kind or not (S.part and S.part.Parent) then build(k) return end
	S.lite = isLite()
	applyLook()
end
for _, a in ipairs({ KEY, AMOUNT_KEY, "SettingPerfParticles", "SettingPerfPreset", "SettingPerfMode" }) do
	player:GetAttributeChangedSignal(a):Connect(refresh)
end
refresh()

---------------------------------------------------------------------
-- 🚶 Placer le volume devant toi (10 fois / s, 5 en léger) + îles / zoom (2 fois / s)
---------------------------------------------------------------------
local acc, check = 0, 0
RunService.Heartbeat:Connect(function(dt)
	if not S.part then return end
	acc += dt
	if acc < (S.lite and 0.2 or 0.1) then return end
	acc = 0
	local cam = workspace.CurrentCamera
	local ch = player.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local alive = root and hum and hum.Health > 0
	if alive and cam then
		local v = root.AssemblyLinearVelocity
		local flat = Vector3.new(v.X, 0, v.Z)
		local dir
		if flat.Magnitude > 4 then
			dir = flat.Unit                                  -- sens de la course
		else
			local lv = cam.CFrame.LookVector
			local fl = Vector3.new(lv.X, 0, lv.Z)
			dir = fl.Magnitude > 0.05 and fl.Unit or Vector3.new(0, 0, -1)   -- là où tu regardes
		end
		local lead = flat * CFG.LEAD
		if lead.Magnitude > CFG.LEAD_MAX then lead = lead.Unit * CFG.LEAD_MAX end
		local center = root.Position + dir * (CFG.AHEAD * S.scale) + lead
			+ Vector3.new(CFG.UPWIND, CFG.UP * S.scale, 0)
		S.part.CFrame = CFrame.lookAt(center, center + dir)
		-- Téléportation / respawn : on remplit le nouveau volume tout de suite
		if S.last and (center - S.last).Magnitude > 80 and S.em.Enabled then
			S.em:Emit(math.floor(S.rate * 4))
		end
		S.last = center
	end
	check += 1
	if check >= (S.lite and 3 or 5) then
		check = 0
		if cam and S.part.Parent ~= cam then
			S.part.Parent = cam   -- caméra remplacée (rare)
		end
		-- 🔭 Dézoom : volume plus grand (même densité) pour ne pas voir ses bords
		if cam and not S.lite then
			local d = (cam.CFrame.Position - cam.Focus.Position).Magnitude
			local sc = 1 + 0.5 * math.clamp((d - 15) / 50, 0, 1)
			sc = math.floor(sc * 4 + 0.5) / 4
			if sc ~= S.scale then S.scale = sc; applyLook() end
		elseif S.scale ~= 1 then
			S.scale = 1; applyLook()
		end
		S.near = alive and nearIsland(root.Position) or false
		local on = alive and not S.near
		if S.em.Enabled ~= on then
			S.em.Enabled = on
			if on then S.em:Emit(math.floor(S.rate * 4)) end   -- il neige déjà quand ça reprend
		end
	end
end)