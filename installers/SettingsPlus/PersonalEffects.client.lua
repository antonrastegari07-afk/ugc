--[[
	PersonalEffects  (LocalScript)   [SettingsPlus v1]
	Emplacement : StarterPlayer > StarterPlayerScripts > PersonalEffects

	❄️ / 🍂 Effets qui tombent autour de TOI tout le long de l'obby
	(Settings > Display > Falling Effects). Toi seul les vois : rien n'est répliqué.

	• Mêmes particules que sur les îles de début / fin (même texture, couleur, taille,
	  rotation, vent) : neige = « Christmas map end 2026 », feuilles = « Halloween map (2026) ».
	• Les particules tombent TOUT DROIT dans le monde : elles ne suivent pas le joueur
	  (seul le point d'apparition, au-dessus de toi, se déplace).
	• Coupé automatiquement près des îles qui ont déjà leurs particules (pas de doublon),
	  quand « Particles » est désactivé (Performance) et quand tu es mort.
	• Optimisé : 1 pièce invisible locale, déplacée 10 fois / s, vérifications 2 fois / s,
	  durée de vie courte (les flocons disparaissent sous toi au lieu de tomber pendant 25 s).
]]

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")

local player = Players.LocalPlayer
local KEY = "SettingFollowFX"

local FX = {
	[1] = { -- ❄️ neige (île de fin de Noël)
		texture = "rbxassetid://137831468", color = Color3.new(1, 0.95, 0.97), light = 1,
		rate = 14, life = NumberRange.new(12, 15),
	},
	[2] = { -- 🍂 feuilles (île Halloween)
		texture = "rbxassetid://6475162564", color = Color3.new(0.816, 0.251, 0), light = 0.6,
		rate = 9, life = NumberRange.new(12, 15),
	},
}
-- Textures des particules des îles (pour couper près d'elles)
local ISLAND_TEX = { ["137831468"] = true, ["6475162564"] = true }

local AREA     = 70     -- studs : largeur de la zone où les flocons apparaissent
local HEIGHT   = 20     -- studs au-dessus de la tête
local UPWIND   = -12    -- le vent pousse vers +X : on décale l'apparition pour qu'ils arrivent sur toi
local LEAD     = 2.5    -- secondes d'avance quand tu cours (apparition devant toi)
local ISLAND_MARGIN = 30

local S = { part = nil, em = nil, kind = 0, islands = setmetatable({}, { __mode = "k" }), near = false }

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
			if math.abs(lp.X) < sz.X / 2 + ISLAND_MARGIN and math.abs(lp.Z) < sz.Z / 2 + ISLAND_MARGIN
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
-- ✨ L'émetteur local
---------------------------------------------------------------------
local function destroy()
	if S.part then S.part:Destroy() end
	S.part, S.em, S.kind = nil, nil, 0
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
	part.Size = Vector3.new(AREA, 1, AREA)
	local em = Instance.new("ParticleEmitter")
	em.Texture = def.texture
	em.Color = ColorSequence.new(def.color)
	em.LightEmission, em.LightInfluence, em.Brightness = def.light, 1, 1
	em.Size = NumberSequence.new(0.3)
	em.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.402, 0), NumberSequenceKeypoint.new(1, 1),
	})
	em.Lifetime = def.life
	em.Speed = NumberRange.new(0.5)
	em.Acceleration = Vector3.new(2, -3, 0)
	em.Drag = 1
	em.SpreadAngle = Vector2.new(100, -100)
	em.Rotation = NumberRange.new(-360, 360)
	em.RotSpeed = NumberRange.new(-50, 50)
	em.EmissionDirection = Enum.NormalId.Bottom
	em.LockedToPart = false          -- 🌍 les particules restent dans le monde : elles tombent tout droit
	em.VelocityInheritance = 0
	em.Rate = UIS.TouchEnabled and math.ceil(def.rate * 0.6) or def.rate   -- 📱 un peu moins sur mobile
	em.Parent = part
	part.Parent = cam                -- Camera = 100 % local
	S.part, S.em, S.kind = part, em, kind
end

local function wanted()
	local k = tonumber(player:GetAttribute(KEY)) or 0
	if not FX[k] then return 0 end
	if player:GetAttribute("SettingPerfParticles") == false then return 0 end
	return k
end

local function refresh()
	local k = wanted()
	if k == 0 then destroy() return end
	if k ~= S.kind or not (S.part and S.part.Parent) then build(k) end
end
player:GetAttributeChangedSignal(KEY):Connect(refresh)
player:GetAttributeChangedSignal("SettingPerfParticles"):Connect(refresh)
refresh()

---------------------------------------------------------------------
-- 🚶 Suivre (10 fois / s) + couper près des îles (2 fois / s)
---------------------------------------------------------------------
local acc, check = 0, 0
RunService.Heartbeat:Connect(function(dt)
	if not S.part then return end
	acc += dt
	if acc < 0.1 then return end
	acc = 0
	local ch = player.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local alive = root and hum and hum.Health > 0
	if alive then
		local v = root.AssemblyLinearVelocity
		local lead = Vector3.new(v.X, 0, v.Z) * LEAD
		if lead.Magnitude > 40 then lead = lead.Unit * 40 end
		S.part.CFrame = CFrame.new(root.Position + Vector3.new(UPWIND, HEIGHT, 0) + lead)
	end
	check += 1
	if check >= 5 then
		check = 0
		if S.part.Parent ~= workspace.CurrentCamera then
			S.part.Parent = workspace.CurrentCamera   -- caméra remplacée (rare)
		end
		S.near = alive and nearIsland(root.Position) or false
		local on = alive and not S.near
		if S.em.Enabled ~= on then S.em.Enabled = on end
	end
end)
