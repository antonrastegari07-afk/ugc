--[[
	AimAssistFN  (ModuleScript)  — [AimAssist165]
	Emplacement : ReplicatedStorage > WeaponSystem > AimAssistFN

	Aide à la visée façon Fortnite, pour MOBILE et MANETTE seulement (la souris PC n'en a pas).
	Tout passe par la CAMÉRA (la balle n'est jamais déviée ici) :
	  1) RALENTISSEMENT : le viseur ralentit quand il passe sur un ennemi.
	  2) SUIVI : si l'ennemi bouge (ou si tu te déplaces), la caméra le suit en partie.
	  3) AIMANT LÉGER : en bougeant, le viseur glisse doucement vers le torse.
	  4) AIMANT DE VISÉE : quand tu commences à viser près d'un ennemi, petit glissement vers son torse
	     (une fois par visée, 0,5 s d'attente entre deux : impossible à spammer).
	Toujours vers le TORSE, jamais la tête. Plus faible de loin (et de plus en plus vite).
	[AimAssist165] TÊTE PROTÉGÉE : si ton viseur est déjà sur la tête, l'aide ne le tire PAS vers le
	torse (ni l'aimant léger, ni l'aimant de visée). Le suivi garde ta visée sur la tête. Le headshot
	reste à faire toi-même, mais il redevient possible (v164 te ramenait toujours au torse).
	Tout est mesuré en ANGLE (pas en pixels) : c'est donc IDENTIQUE dans la lunette du sniper.

	Le WeaponController appelle :
	  • AA.Step(dt, ctx)  à chaque image (caméra scriptée) → renvoie dYaw, dPitch à ajouter à la caméra
	  • AA.Friction()     quand le joueur tourne la vue → multiplicateur de vitesse (1 = normal)
	Rien ne tourne quand aucune arme n'est en main : c'est le WeaponController qui appelle.
]]

local Players           = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local AA = {}

-- ═════════════════════════════ RÉGLAGES ═════════════════════════════
-- Angles en DEGRÉS, mesurés depuis le BORD du torse (de près, le torse est large : l'aide marche
-- dès que le viseur est sur le corps ou juste à côté).
AA.Config = {
	Enabled = true,
	Mobile = {
		Radius         = 6.5,   -- zone où le SUIVI et l'aimant léger agissent
		FrictionRadius = 2.5,   -- zone du ralentissement
		Friction       = 0.35,  -- 0.35 = la vue tourne 35 % moins vite sur la cible
		AimFriction    = 0.45,  -- pareil en visée
		Track          = 0.55,  -- part du mouvement de l'ennemi suivie (0 = rien, 1 = colle)
		Center         = 1.6,   -- aimant léger (seulement quand tu bouges ou tournes la vue)
	},
	Gamepad = {
		Radius         = 6.0,
		FrictionRadius = 2.5,
		Friction       = 0.40,  -- remplacés par CombatSettings.Gamepad.AimSlowdown s'ils existent
		AimFriction    = 0.50,
		Track          = 0.50,
		Center         = 1.3,
	},
	AdsPull = {
		Enabled  = true,
		Radius   = 5.0,   -- l'ennemi doit déjà être près du viseur (degrés)
		Amount   = 0.60,  -- part de l'écart rattrapée (léger : jamais pile sur la cible)
		Time     = 0.15,  -- secondes
		Cooldown = 0.5,   -- secondes entre deux aimants de visée
		MaxDist  = 120,   -- studs
	},
	FullUntil = 20,    -- [AimAssist165] studs : aide complète jusqu'ici (avant 35)
	ZeroAt    = 150,   -- [AimAssist165] studs : plus d'aide au-delà (avant 220)
	FalloffCurve = 2,  -- [AimAssist165] 2 = baisse plus vite de loin (à mi-chemin : 25 % au lieu de 50 %)
	HeadHalf   = 0.6,  -- [AimAssist165] studs : demi-taille de la tête
	HeadMargin = 0.35, -- [AimAssist165] studs : petite marge autour de la tête (viseur « sur la tête »)
	BodyHalf  = 1.2,   -- studs : demi-largeur du torse (pour mesurer depuis le bord)
	InputGrace = 0.25, -- s : l'aimant léger agit seulement si tu as bougé / tourné la vue récemment
}

do -- harmonie avec les réglages manette déjà présents (CombatSettings)
	local ok, CS = pcall(function()
		return require(script.Parent:WaitForChild("CombatSettings", 5))
	end)
	local A = ok and type(CS) == "table" and CS.Gamepad and CS.Gamepad.AimSlowdown
	if type(A) == "table" then
		if type(A.Strength) == "number" then AA.Config.Gamepad.Friction = A.Strength end
		if type(A.AimStrength) == "number" then AA.Config.Gamepad.AimFriction = A.AimStrength end
	end
end

-- ═════════════════════════════ ÉTAT ═════════════════════════════
local player = Players.LocalPlayer
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local st = {
	target = nil,        -- modèle suivi
	lastYaw = nil, lastPitch = nil,
	frictionW = 0,       -- 0..1 : à quel point le viseur est sur la cible (image précédente)
	aiming = false, aimingPad = false,
	lastPullAt = -math.huge,
	pull = nil,          -- { yaw, pitch, t }
	lastLookAt = -math.huge,
	gamepad = false,
}

local function wrap(a)
	return (a + math.pi) % (2 * math.pi) - math.pi
end
local function yawPitchOf(v)
	return math.atan2(-v.X, -v.Z), math.asin(math.clamp(v.Y, -1, 1))
end
local function smooth(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local function isEnemy(model, ctx)
	if not model or model == player.Character then return false end
	local hum = model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end
	local p = Players:GetPlayerFromCharacter(model)
	if p then
		if p == player then return false end
		-- même règle que les armes (IsEnemyPlayer du WeaponController) quand elle est fournie
		if ctx and ctx.isEnemyPlayer then return ctx.isEnemyPlayer(p) == true end
		if player.Neutral or p.Neutral then return true end
		return p.TeamColor ~= player.TeamColor
	end
	return CollectionService:HasTag(model, "ArenaBot")
end

local function torsoOf(model)
	return model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
		or model:FindFirstChild("HumanoidRootPart")
end

local function falloff(dist)
	local C = AA.Config
	if dist <= C.FullUntil then return 1 end
	if dist >= C.ZeroAt then return 0 end
	return (1 - (dist - C.FullUntil) / (C.ZeroAt - C.FullUntil)) ^ (C.FalloffCurve or 1)   -- [AimAssist165] courbe
end

-- meilleure cible : plus petit angle (depuis le bord du torse) dans le rayon
local function findTarget(cam, P, ctx)
	local camCF = cam.CFrame
	local camPos, look = camCF.Position, camCF.LookVector
	local radius = math.rad(P.Radius)
	local best, bestErr, bestPart, bestDist = nil, math.huge, nil, 0
	local function try(model)
		if not isEnemy(model, ctx) then return end
		local part = torsoOf(model)
		if not part then return end
		local off = part.Position - camPos
		local dist = off.Magnitude
		if dist < 0.5 or dist >= AA.Config.ZeroAt then return end
		local ang = math.acos(math.clamp(look:Dot(off / dist), -1, 1))
		local err = math.max(0, ang - math.atan(AA.Config.BodyHalf / dist))
		if err < radius and err < bestErr then
			best, bestErr, bestPart, bestDist = model, err, part, dist
		end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and p.Character then try(p.Character) end
	end
	for _, b in ipairs(CollectionService:GetTagged("ArenaBot")) do
		if b:IsA("Model") then try(b) end
	end
	if not best then return nil end
	-- ligne de vue : un seul rayon, pour la meilleure cible seulement
	rayParams.FilterDescendantsInstances = { player.Character, ctx.vm, best, cam }
	local hit = workspace:Raycast(camPos, bestPart.Position - camPos, rayParams)
	if hit then return nil end
	return best, bestPart, bestErr, bestDist
end

-- ═════════════════════════════ API ═════════════════════════════
-- ctx = { vm = viewmodel, aiming = bool, gamepad = bool, isEnemyPlayer = function(player) }
function AA.Step(dt, ctx)
	local C = AA.Config
	local cam = workspace.CurrentCamera
	if not C.Enabled or not cam or not player.Character then
		st.target, st.frictionW = nil, 0
		return 0, 0
	end
	st.gamepad = ctx.gamepad == true
	local P = st.gamepad and C.Gamepad or C.Mobile
	local now = os.clock()
	st.lastStep = now
	local dYaw, dPitch = 0, 0

	local model, part, err, dist = findTarget(cam, P, ctx)
	local camYaw, camPitch = yawPitchOf(cam.CFrame.LookVector)
	-- [AimAssist165] viseur sur la tête ? → on ne le tire jamais vers le torse
	local onHead = false
	if model then
		local h = model:FindFirstChild("Head")
		if h then
			local off = h.Position - cam.CFrame.Position
			local hd = off.Magnitude
			if hd > 0.5 then
				local ang = math.acos(math.clamp(cam.CFrame.LookVector:Dot(off / hd), -1, 1))
				onHead = ang <= math.atan((C.HeadHalf + C.HeadMargin) / hd)
			end
		end
	end

	-- 4) aimant de visée : au DÉBUT de la visée seulement
	local aiming = ctx.aiming == true
	if aiming and not st.aiming and C.AdsPull.Enabled and model and not onHead   -- [AimAssist165] pas sur la tête
		and now - st.lastPullAt >= C.AdsPull.Cooldown
		and err <= math.rad(C.AdsPull.Radius) and dist <= C.AdsPull.MaxDist then
		local ty, tp = yawPitchOf((part.Position - cam.CFrame.Position).Unit)
		st.pull = { yaw = wrap(ty - camYaw) * C.AdsPull.Amount, pitch = (tp - camPitch) * C.AdsPull.Amount, t = 0 }
		st.lastPullAt = now
	end
	if not aiming or onHead then st.pull = nil end   -- [AimAssist165] arrivé sur la tête : on arrête de tirer
	st.aiming = aiming
	if st.pull then
		local p = st.pull
		local t0 = p.t
		p.t = math.min(C.AdsPull.Time, p.t + dt)
		local k = smooth(p.t / C.AdsPull.Time) - smooth(t0 / C.AdsPull.Time)
		dYaw += p.yaw * k
		dPitch += p.pitch * k
		if p.t >= C.AdsPull.Time then st.pull = nil end
	end

	if not model then
		st.target, st.lastYaw, st.lastPitch, st.frictionW = nil, nil, nil, 0
		return dYaw, dPitch
	end

	local fall = falloff(dist)
	-- pleine force tant que le viseur est près du corps (1er tiers de la zone), puis baisse jusqu'au bord
	local w = math.min(1, 1.5 * (1 - err / math.rad(P.Radius)))
	local ty, tp = yawPitchOf((part.Position - cam.CFrame.Position).Unit)

	-- 2) suivi : on suit une partie du mouvement de l'ennemi (par rapport à toi).
	--    Mesuré depuis TA TÊTE (pas la caméra) : en 3e personne la caméra tourne autour du perso, et
	--    mesurer depuis elle ferait « résister » la vue quand tu tournes toi-même.
	local head = player.Character:FindFirstChild("Head")
	local origin = head and head.Position or cam.CFrame.Position
	local oy, op = yawPitchOf((part.Position - origin).Unit)
	if st.target == model and st.lastYaw then
		local my = wrap(oy - st.lastYaw)
		local mp = op - st.lastPitch
		if math.abs(my) < 0.2 and math.abs(mp) < 0.2 then   -- pas de saut (téléportation, respawn)
			dYaw += my * P.Track * fall * w
			dPitch += mp * P.Track * 0.6 * fall * w
		end
	end
	st.target, st.lastYaw, st.lastPitch = model, oy, op

	-- 3) aimant léger : seulement si le joueur joue (bouge ou tourne la vue)
	local hum = player.Character:FindFirstChildOfClass("Humanoid")
	local moving = hum ~= nil and hum.MoveDirection.Magnitude > 0.1
	if not onHead and (moving or now - st.lastLookAt < C.InputGrace) then   -- [AimAssist165] tête protégée
		local k = math.min(1, P.Center * fall * w * dt)
		dYaw += wrap(ty - camYaw) * k
		dPitch += (tp - camPitch) * k * 0.6
	end

	-- 1) ralentissement (utilisé par Friction() à la prochaine rotation)
	local fr = math.rad(P.FrictionRadius)
	st.frictionW = (err < fr) and (1 - err / fr) * fall or 0
	return dYaw, dPitch
end

-- multiplicateur de vitesse de la vue (1 = normal). Appelé quand le joueur tourne la vue.
function AA.Friction()
	st.lastLookAt = os.clock()
	if not AA.Config.Enabled or st.frictionW <= 0 then return 1 end
	if os.clock() - (st.lastStep or -math.huge) > 0.2 then return 1 end   -- l'aide ne tourne plus (caméra normale) : rien de collé
	local P = st.gamepad and AA.Config.Gamepad or AA.Config.Mobile
	local s = st.aiming and P.AimFriction or P.Friction
	return 1 - math.clamp(s, 0, 0.9) * st.frictionW
end

-- arme rangée / mort : on oublie tout
function AA.Reset()
	st.target, st.lastYaw, st.lastPitch, st.frictionW, st.pull, st.aiming = nil, nil, nil, 0, nil, false
end

return AA
