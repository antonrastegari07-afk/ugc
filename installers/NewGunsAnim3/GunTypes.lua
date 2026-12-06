-- ============================================================
-- GunTypes  (ModuleScript)
-- Emplacement : ReplicatedStorage/WeaponSystem/GunTypes
-- ============================================================
-- UN cerveau par TYPE d'arme pour les guns du dossier ServerStorage/NewGuns.
-- Chaque gun n'a qu'une petite ModuleScript « Stats » (dégâts, cadence,
-- chargeur, viseur, sons). Tout le reste vient d'ici, par type :
--   • la logique de tir (semi, auto, rafale, pompe + plombs, verrou)
--   • les animations 1re ET 3e personne (sortie, armement, rechargement
--     normal + à vide, inspection), reprises de TES armes réglées
--     (AK47, Deagle, Magnum, AutoPistol, ShotGun, Sniper, RPG)
--   • la visée par type de viseur (iron, red dot, holo, x2, x3, x4, sniper)
--   • les sons (ceux de tes armes + ta banque ReplicatedStorage/WeaponSounds)
-- Le tir passe toujours par ton WeaponController / WeaponServer : rien
-- de parallèle. Tu changes une animation ici → tout le type suit.
-- ============================================================
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GunTypes = {}
local id = CFrame.new()
local rad = math.rad

local function copy(t)
	if type(t) ~= "table" then return t end
	local o = {}
	for k, v in pairs(t) do o[k] = copy(v) end
	return o
end
local function merge(dst, src)
	for k, v in pairs(src) do
		if type(v) == "table" and type(dst[k]) == "table" and #v == 0 then merge(dst[k], v)
		else dst[k] = copy(v) end
	end
	return dst
end
GunTypes.copy, GunTypes.merge = copy, merge

-- ════════════════════════════════════════════════════════════
-- 🎬 ANIMATIONS (poses par keyframes sur les bras, comme tes armes)
-- ════════════════════════════════════════════════════════════
-- Rechargement de fusil = celui de TON AK47 (le même que la Scar / l'AutoPistol)
local RIFLE_KEYS = {
	{ t = 0.00, r = id, l = id },
	{ t = 0.05, ease = "out", r = CFrame.Angles(0, rad(6), rad(3)),
		l = CFrame.new(0.08, -0.10, 0.05) * CFrame.Angles(rad(8), 0, 0) },
	{ t = 0.16, ease = "in", r = CFrame.Angles(0, rad(14), rad(6)),
		l = CFrame.new(0.10, -0.30, 0.12) * CFrame.Angles(rad(20), 0, rad(-6)) },
	{ t = 0.30, ease = "out", r = CFrame.Angles(0, rad(16), rad(7)),
		l = CFrame.new(0.02, -0.95, 0.14) * CFrame.Angles(rad(42), 0, 0) },
	{ t = 0.44, ease = "out", r = CFrame.Angles(0, rad(16), rad(7)),
		l = CFrame.new(-0.02, -0.40, 0.24) * CFrame.Angles(rad(34), 0, rad(8)) },
	{ t = 0.54, ease = "out", r = CFrame.new(0, -0.02, 0) * CFrame.Angles(0, rad(11), rad(4)),
		l = CFrame.new(0.00, -0.18, 0.14) * CFrame.Angles(rad(16), 0, rad(6)) },
	{ t = 0.62, ease = "in", r = CFrame.Angles(0, rad(5), 0),
		l = CFrame.new(-0.04, -0.06, 0.05) * CFrame.Angles(rad(4), 0, rad(-3)) },
	{ t = 0.68, ease = "in", r = CFrame.new(0, 0, 0.04) * CFrame.Angles(0, rad(4), 0),
		l = CFrame.new(-0.05, -0.01, 0.02) * CFrame.Angles(rad(1), 0, 0) },
	{ t = 0.76, ease = "out", r = CFrame.Angles(0, rad(2), rad(-2)),
		l = CFrame.new(0.10, 0.03, -0.03) * CFrame.Angles(0, rad(-5), 0) },
	{ t = 0.84, ease = "out", r = CFrame.new(0, -0.01, -0.02) * CFrame.Angles(0, rad(2), rad(-10)),
		l = CFrame.new(0.17, 0.04, -0.09) * CFrame.Angles(0, rad(-9), 0) },
	{ t = 0.90, ease = "in", r = CFrame.new(0, -0.015, -0.04) * CFrame.Angles(0, rad(2), rad(-16)),
		l = CFrame.new(0.21, 0.025, -0.14) * CFrame.Angles(0, rad(-11), 0) },
	{ t = 0.95, ease = "snap", r = CFrame.new(0, 0, -0.01) * CFrame.Angles(0, rad(1), rad(3)),
		l = CFrame.new(0.06, 0.00, 0.00) },
	{ t = 1.00, ease = "out", r = id, l = id },
}
-- Rechargement TACTIQUE (il reste une balle en chambre) : même geste, SANS
-- tirer la culasse → plus court. Les 8 premières poses de l'AK, recalées.
local function tactical(keys, cutT, endT)
	local out = {}
	for _, k in ipairs(keys) do
		if k.t <= cutT then
			local c = copy(k); c.t = k.t / cutT * endT
			table.insert(out, c)
		end
	end
	table.insert(out, { t = 1.00, ease = "out", r = id, l = id })
	return out
end
local RIFLE_TAC_KEYS = tactical(RIFLE_KEYS, 0.68, 0.86)

-- Pistolet = celui de TON Deagle (et du Magnum)
local PISTOL_KEYS = {
	{ t = 0.00, r = id, l = id },
	{ t = 0.14, ease = "in", r = CFrame.Angles(0, rad(18), rad(8)),
		l = CFrame.new(0.15, -0.55, 0.00) * CFrame.Angles(rad(20), 0, 0) },
	{ t = 0.32, ease = "out", r = CFrame.Angles(0, rad(18), rad(8)),
		l = CFrame.new(0.10, -1.15, 0.10) * CFrame.Angles(rad(45), 0, 0) },
	{ t = 0.50, ease = "out", r = CFrame.Angles(0, rad(14), rad(6)),
		l = CFrame.new(0.02, -0.55, 0.18) * CFrame.Angles(rad(25), 0, 0) },
	{ t = 0.60, ease = "out", r = CFrame.new(0, -0.04, 0) * CFrame.Angles(0, rad(12), rad(4)),
		l = CFrame.new(0.00, -0.32, 0.12) * CFrame.Angles(rad(14), 0, 0) },
	{ t = 0.72, ease = "in", r = CFrame.Angles(0, rad(8), 0),
		l = CFrame.new(-0.05, -0.10, 0.20) * CFrame.Angles(rad(6), 0, 0) },
	{ t = 0.82, ease = "in", r = CFrame.new(0, 0, 0.06) * CFrame.Angles(0, rad(6), 0),
		l = CFrame.new(-0.05, -0.05, 0.26) * CFrame.Angles(rad(4), 0, 0) },
	{ t = 0.90, ease = "snap", r = CFrame.new(0, 0, 0.01), l = CFrame.new(-0.02, -0.03, 0.10) },
	{ t = 1.00, ease = "out", r = id, l = id },
}
local PISTOL_TAC_KEYS = tactical(PISTOL_KEYS, 0.82, 0.90)

-- Verrou = celui de TON Sniper
local BOLT_KEYS = {
	{ t = 0.00, r = id, l = id },
	{ t = 0.12, ease = "out", r = CFrame.Angles(0, 0, rad(-22)) * CFrame.new(0, 0.05, 0),
		l = CFrame.new(0.06, 0, 0.10) * CFrame.Angles(rad(4), 0, 0) },
	{ t = 0.22, ease = "in", r = CFrame.Angles(0, 0, rad(-18)) * CFrame.new(0, 0.05, 0.22),
		l = CFrame.new(0.10, 0.10, 0.14) * CFrame.Angles(rad(10), 0, 0) },
	{ t = 0.36, ease = "out", r = CFrame.Angles(0, 0, rad(-8)) * CFrame.new(0, 0.30, 0.10),
		l = CFrame.new(0.08, 0.12, 0.18) * CFrame.Angles(rad(16), rad(-6), 0) },
	{ t = 0.52, ease = "out", r = CFrame.Angles(0, 0, rad(-4)) * CFrame.new(0, 0.20, 0.05),
		l = CFrame.new(0.06, 0.08, 0.22) * CFrame.Angles(rad(22), rad(-8), 0) },
	{ t = 0.64, ease = "in", r = CFrame.Angles(0, 0, rad(-20)) * CFrame.new(0, 0.04, 0.08),
		l = CFrame.new(0.04, 0.04, 0.14) * CFrame.Angles(rad(10), rad(-4), 0) },
	{ t = 0.76, ease = "snap", r = CFrame.Angles(0, 0, rad(-5)) * CFrame.new(0, 0.02, 0.02),
		l = CFrame.new(0.02, 0.02, 0.06) * CFrame.Angles(rad(4), 0, 0) },
	{ t = 1.00, ease = "out", r = id, l = id },
}
-- Lance-roquette = celui de TON RPG
local ROCKET_KEYS = {
	{ t = 0.00, r = id, l = id },
	{ t = 0.22, ease = "out", r = CFrame.Angles(0, rad(6), rad(4)),
		l = CFrame.new(0.10, -1.05, 0.15) * CFrame.Angles(rad(48), 0, 0) },
	{ t = 0.48, ease = "out", r = CFrame.Angles(0, rad(10), rad(6)),
		l = CFrame.new(-0.05, -0.35, 0.45) * CFrame.Angles(rad(26), rad(8), 0) },
	{ t = 0.64, ease = "out", r = CFrame.new(0, -0.02, 0) * CFrame.Angles(0, rad(7), rad(3)),
		l = CFrame.new(-0.02, -0.18, 0.30) * CFrame.Angles(rad(14), 0, 0) },
	{ t = 0.78, ease = "in", r = CFrame.new(0, 0, 0.05),
		l = CFrame.new(-0.02, -0.10, -0.05) * CFrame.Angles(rad(4), 0, 0) },
	{ t = 0.90, ease = "out", r = CFrame.new(0, 0, -0.01), l = CFrame.new(0.04, -0.02, 0.02) },
	{ t = 1.00, ease = "out", r = id, l = id },
}
-- 🔍 INSPECTION (touche V / bouton mobile) : on tourne l'arme pour la regarder
local INSPECT_LONG = {
	{ t = 0.00, r = id, l = id },
	{ t = 0.16, ease = "out", r = CFrame.Angles(rad(4), rad(-10), rad(-24)),
		l = CFrame.new(0.06, -0.08, 0.10) * CFrame.Angles(rad(6), 0, 0) },
	{ t = 0.40, ease = "linear", r = CFrame.Angles(rad(5), rad(-12), rad(-28)),
		l = CFrame.new(0.08, -0.10, 0.12) * CFrame.Angles(rad(8), 0, 0) },
	{ t = 0.56, ease = "out", r = CFrame.Angles(rad(-2), rad(10), rad(22)),
		l = CFrame.new(-0.04, -0.20, 0.06) * CFrame.Angles(rad(14), 0, 0) },
	{ t = 0.80, ease = "linear", r = CFrame.Angles(rad(-3), rad(12), rad(26)),
		l = CFrame.new(-0.05, -0.22, 0.08) * CFrame.Angles(rad(16), 0, 0) },
	{ t = 1.00, ease = "out", r = id, l = id },
}
local INSPECT_PISTOL = {
	{ t = 0.00, r = id, l = id },
	{ t = 0.18, ease = "out", r = CFrame.Angles(rad(6), rad(-14), rad(-38)),
		l = CFrame.new(0.10, -0.35, 0.05) * CFrame.Angles(rad(18), 0, 0) },
	{ t = 0.42, ease = "linear", r = CFrame.Angles(rad(8), rad(-16), rad(-42)),
		l = CFrame.new(0.10, -0.38, 0.05) * CFrame.Angles(rad(20), 0, 0) },
	{ t = 0.60, ease = "out", r = CFrame.Angles(rad(-4), rad(16), rad(34)),
		l = CFrame.new(0.10, -0.40, 0.05) * CFrame.Angles(rad(20), 0, 0) },
	{ t = 0.82, ease = "linear", r = CFrame.Angles(rad(-5), rad(18), rad(38)),
		l = CFrame.new(0.10, -0.40, 0.05) * CFrame.Angles(rad(20), 0, 0) },
	{ t = 1.00, ease = "out", r = id, l = id },
}
local INSPECT_SOUNDS = { { t = 0.10, name = "InspA" }, { t = 0.52, name = "InspB" } }

-- Armement de sortie d'arme = celui de TON AK47
local RIFLE_COCK = {
	Enabled = true, Time = 0.45, OnlyFirstEquip = true,
	Sound = "Cock", SoundRelease = "CockRelease",
	LeftGrab    = CFrame.new(-0.350, -0.300, 0.320) * CFrame.Angles(rad(-3.0), rad(-20.0), rad(-10.0)),
	PullBack    = CFrame.new(-0.200, 0.350, 0.550) * CFrame.Angles(rad(0.0), rad(10.0), rad(0.0)),
	RightGuide  = CFrame.new(0.000, 0.000, -0.010) * CFrame.Angles(rad(0.0), rad(3.0), rad(-19.0)),
	RightSettle = CFrame.new(-0.600, 0.000, -0.050) * CFrame.Angles(rad(0.0), rad(-1.0), rad(0.0)),
}
local RIFLE_EQUIP = {
	Overshoot = 0.12, Cock = RIFLE_COCK,
	FromR     = CFrame.new(-0.450, -0.600, 0.250) * CFrame.Angles(rad(35.0), rad(-12.0), rad(6.0)),
	FromL     = CFrame.new(0.080, -0.700, 0.200) * CFrame.Angles(rad(32.0), rad(8.0), rad(0.0)),
	FromBackR = CFrame.new(-0.350, 0.150, 0.550) * CFrame.Angles(rad(-55.0), rad(35.0), rad(-25.0)),
	FromBackL = CFrame.new(0.100, -0.550, 0.300) * CFrame.Angles(rad(40.0), rad(10.0), rad(0.0)),
}
-- Verrou de TON Sniper (à la sortie ET après chaque tir)
local BOLT_COCK = {
	Enabled = true, Time = 0.55, OnlyFirstEquip = true,
	AfterShot = true, AfterShotDelay = 0.18, AfterShotTime = 0.52,
	Sound = "BoltLift", SoundRelease = "BoltLock",
	LeftGrab    = CFrame.new(0.200, -0.100, 0.320) * CFrame.Angles(rad(14), rad(-10), rad(-18)),
	PullBack    = CFrame.new(0.220, -0.090, 0.620) * CFrame.Angles(rad(10), rad(-12), rad(-22)),
	RightGuide  = CFrame.new(0.000, -0.020, 0.030) * CFrame.Angles(rad(-2), rad(6), rad(-8)),
	RightSettle = CFrame.new(0.000, -0.010, 0.020) * CFrame.Angles(rad(1), rad(2), rad(-2)),
}

-- ════════════════════════════════════════════════════════════
-- 👐 PRISE EN MAIN (3e personne + bras du viewmodel)
-- ════════════════════════════════════════════════════════════
local function W(x, y, z, a, b, c) return CFrame.new(x, y, z) * CFrame.fromEulerAnglesXYZ(rad(a), rad(b), rad(c)) end
local WELDS = {
	rifle   = { Left = W(-0.1, 1.25, 0.6, 290, 10, -90),   Right = W(-1, -0.2, 0.35, -90, -15, 0) },     -- AK47 / Scar
	pistol  = { Left = W(-0.35, 1.00, 0.80, 298, 5, -90),  Right = W(-0.85, -0.12, 0.50, -98, -10, 0) }, -- Deagle / Magnum
	smg     = { Left = W(-0.30, 1.05, 0.75, 295, 6, -90),  Right = W(-0.90, -0.15, 0.45, -95, -12, 0) }, -- AutoPistol
	shotgun = { Left = W(-0.05, 1.35, 0.70, 288, 8, -90),  Right = W(-1, -0.20, 0.40, -90, -14, 0) },    -- ShotGun
	sniper  = { Left = W(-0.05, 1.40, 0.80, 286, 7, -90),  Right = W(-1, -0.18, 0.45, -90, -12, 0) },    -- Sniper
}

-- ════════════════════════════════════════════════════════════
-- 🔊 SONS (aucun nouveau son : ceux de tes armes + ta banque WeaponSounds)
-- ════════════════════════════════════════════════════════════
GunTypes.FireSounds = {   -- = le FireSound de tes armes
	AK     = { Id = "rbxassetid://140727869605556", Volume = 0.225 },  -- AK47
	WEST   = { Id = "rbxassetid://139512769585750", Volume = 0.2 },    -- Scar / M4A1
	RIFLE  = { Id = "rbxassetid://131859931053603", Volume = 0.5 },    -- Rifle_shot (Scar)
	SEMI   = { Id = "rbxassetid://113450029049580", Volume = 0.5 },    -- Semi auto rifle gunshot (Scar)
	SMG    = { Id = "rbxassetid://83499239189264",  Volume = 0.5 },    -- AutoPistol
	PISTOL = { Id = "rbxassetid://95663900382635",  Volume = 0.15 },   -- Deagle
	REV    = { Id = "rbxassetid://121976335605827", Volume = 0.3 },    -- Magnum
	SG     = { Id = "rbxassetid://4804954860",      Volume = 0.25 },   -- ShotGun
	SNIPER = { Id = "rbxassetid://5700090398",      Volume = 0.15 },   -- Sniper
	LMG    = { Id = "rbxassetid://130364388010467", Volume = 0.335 },  -- Minigun
	RPG    = { Id = "rbxassetid://8737374518",      Volume = 0.5 },    -- RPG
}
local BASE_SOUNDS = {
	EquipSound = { Id = "rbxassetid://81773962988167", Volume = 0.88 },
	Tick       = { Id = "rbxasset://sounds//clickfast.wav", Volume = 0.102 },
}
local RELOAD_SOUND = {   -- le Sound « Reload » de tes armes
	rifle = { Id = "http://www.roblox.com/asset/?id=2691591", Volume = 0.15 },
	pistol = { Id = "rbxassetid://99022682320295", Volume = 0.15 },
	shotgun = { Id = "http://roblox.com/asset/?id=10209845", Volume = 0.25 },   -- une cartouche qui entre
	rocket = { Id = "rbxassetid://5278373892", Volume = 0.5 },
}
-- noms utilisés par les animations → chemin dans ReplicatedStorage/WeaponSounds
local BANK = {
	common = { InspA = "Character/Cloth Movement SFX", InspB = "Clicks/Gun Grab Hard Grabs 6 (SFX)" },
	rifleAK = { MagOut = "Mags/AKM Mag Out", MagDrop = "Mags/BCM Mag Drop", MagIn = "Mags/AKM Mag In",
		Bolt = "Bolts/AKM Bolt Back", Cock = "Bolts/ak74_bolt_back_new", CockRelease = "Bolts/MP5 Bolt Release" },
	rifle = { MagOut = "Mags/M4A1 Mag Out", MagDrop = "Mags/BCM Mag Drop", MagIn = "Mags/New M4A1 Mag In",
		Bolt = "Bolts/MP5 Bolt Release", Cock = "Bolts/MP5 Bolt Back", CockRelease = "Bolts/MP5 Bolt Release" },
	smg = { MagOut = "Mags/Glock Mag Out", MagDrop = "Mags/MCX Mag Drop", MagIn = "Mags/MP5 Mag In",
		Bolt = "Bolts/MP5 Bolt Release", Slide = "Bolts/MP5 Bolt Release", Cock = "Bolts/MP5 Bolt Back",
		CockRelease = "Bolts/MP5 Bolt Release" },
	pistol = { MagOut = "Mags/Glock Mag Out", MagDrop = "Shells/9mmConcrete_shell_drop03", MagIn = "Mags/Glock Mag In",
		Slide = "Bolts/MP5 Bolt Release" },
	revolver = { CylOut = "Clicks/mmod revolver cylinder out", Eject = "Clicks/eject bullets revolver h1 high quality",
		BulletsIn = "Clicks/mmod revolver bullets in", CylIn = "Clicks/mmod revolver cylinder in",
		Hammer = "Clicks/revolver hammer" },
	bolt = { BoltLift = "Bolts/kar98k bolt", BoltBack = "Bolts/Kar98K Bolt Back", RoundIn = "Clicks/HuntingBulletInsert-1",
		BoltFwd = "Bolts/Kar98K Bolt Forward", BoltLock = "Bolts/Kar98_foley_reload_dry_bolt_close_01" },
	shotgun = { Pump = "Pumps/pump back shotgun", PumpFwd = "Pumps/shotgun_pump_forward" },
	lmg = { MagOut = "Mags/AKM Mag Out", MagDrop = "Mags/Ammo Rounds Drop 2 (SFX)", MagIn = "Mags/MAG pick up",
		Bolt = "Bolts/AKM Bolt Back", Cock = "Bolts/AKM Bolt Back", CockRelease = "Bolts/MP5 Bolt Release" },
	rocket = { RocketGrab = "Clicks/Gun Grab Hard Grabs 6 (SFX)", RocketIn = "Mags/MAG pick up", Lock = "Bolts/MP5 Bolt Release" },
}
-- son de chargeur spécial pour quelques pistolets (ta banque en a)
local PISTOL_MAG_IN = { ["Desert Eagle"] = "Mags/Desert Eagle Mag In", ["M1911"] = "Mags/BO1 M1911 Mag In",
	["USP"] = "Mags/USP Mag In" }

-- ════════════════════════════════════════════════════════════
-- 🧬 FAMILLES (animations + ressenti) — reprises de tes armes
-- ════════════════════════════════════════════════════════════
local FAMILY = {}
FAMILY.rifle = {   -- AK47
	Weld = "rifle", Bank = "rifle", Reload = "rifle",
	Cfg = {
		Autoshoot = "Simple", EquipSpeed = 1.6, AutoshootCooldown = 0.35, AutoshootBurstTime = 0.45,
		Headshot = { Enabled = true, Sound = "HeadshotSound" },
		DynamicSpread = { Moving = 0.010, Airborne = 0.040, PerShot = 0.0035 },
		Idle = { Speed = 0.85, BobY = 0.007, BobZ = 0.0035, BobX = 0.0025,
			RotPitch = rad(0.35), RotRoll = rad(0.22), RotYaw = rad(0.18) },
		Feel = { RecoilKickBack = 0.04, RecoilKickUp = 3, RecoilRecover = 5, CamUp = 0.35, CamSide = 0.25 },
		ADS = { AimSway = false, Enabled = true, FOV = 60, HipFOV = 70, LerpSpeed = 12,
			VMOffset = CFrame.new(-0.650, -1.200, -0.600) * CFrame.Angles(rad(1.2), rad(-1.9), 0) },
		Equip = RIFLE_EQUIP,
		Inspect = { Enabled = true, Time = 2.2, Keyframes = INSPECT_LONG, SoundTrack = INSPECT_SOUNDS },
		FX = { Tracer = { Color = Color3.fromRGB(255,213,0), LightColor = Color3.new(1,1,0), EveryN = 3 }, ShellsPerShot = 1 },
	},
}
FAMILY.smg = {   -- AutoPistol
	Weld = "smg", Bank = "smg", Reload = "rifle",
	Cfg = {
		Autoshoot = "Simple", EquipSpeed = 1.6, AutoshootCooldown = 0.40, AutoshootBurstTime = 0.35,
		Headshot = { Enabled = true, Sound = "HeadshotSound" },
		DynamicSpread = { Base = 0.004, Moving = 0.014, PerShot = 0.0025, Max = 0.050 },
		Idle = { Speed = 1.05, BobY = 0.006, BobZ = 0.003, BobX = 0.002,
			RotPitch = rad(0.30), RotRoll = rad(0.20), RotYaw = rad(0.16) },
		Feel = { RecoilKickBack = 0.10, RecoilKickUp = 4, RecoilRecover = 16, CamUp = 0.5, CamSide = 0.3 },
		ADS = { AimSway = false, Enabled = true, FOV = 63, HipFOV = 70, LerpSpeed = 13,
			VMOffset = CFrame.new(-0.550, -1.275, -0.250) * CFrame.Angles(rad(-4.5), rad(1.9), 0) },
		Viewmodel = { Offset = CFrame.new(0.000, -1.550, -0.350) * CFrame.Angles(rad(-7.6), rad(-2.0), rad(2.1)) },
		Equip = { Overshoot = 0.16, Cock = RIFLE_COCK },
		Inspect = { Enabled = true, Time = 2.0, Keyframes = INSPECT_LONG, SoundTrack = INSPECT_SOUNDS },
		FX = { Tracer = { Color = Color3.fromRGB(255,213,0), LightColor = Color3.new(1,1,0), EveryN = 3 }, ShellsPerShot = 1 },
	},
}
FAMILY.pistol = {   -- Deagle
	Weld = "pistol", Bank = "pistol", Reload = "pistol",
	Cfg = {
		Autoshoot = "Simple", EquipSpeed = 1.6, AutoshootCooldown = 0.45, AutoshootBurstTime = 0.50,
		Headshot = { Enabled = true, Sound = "HeadshotSound", TextSize = 38 },
		DynamicSpread = { Base = 0.001, Moving = 0.018, Airborne = 0.055, PerShot = 0.010 },
		Idle = { Speed = 0.80, BobY = 0.008, BobZ = 0.004, BobX = 0.003,
			RotPitch = rad(0.40), RotRoll = rad(0.26), RotYaw = rad(0.20) },
		Feel = { RecoilKickBack = 0.35, RecoilKickUp = 14, RecoilRecover = 9, CamUp = 2.2, CamSide = 0.7 },
		ADS = { AimSway = false, Enabled = true, FOV = 55, HipFOV = 70, LerpSpeed = 12, SwayReduce = 0.7,
			VMOffset = CFrame.new(-0.600, -1.425, -0.875) * CFrame.Angles(rad(-7.0), rad(8.5), 0) },
		Viewmodel = { Offset = CFrame.new(0.000, -1.550, -0.450) * CFrame.Angles(rad(-8.4), rad(-0.1), rad(4.0)) },
		Equip = { Overshoot = 0.14 },
		Inspect = { Enabled = true, Time = 1.9, Keyframes = INSPECT_PISTOL, SoundTrack = INSPECT_SOUNDS },
		FX = { Tracer = { Color = Color3.fromRGB(255,213,0), LightColor = Color3.new(1,1,0), EveryN = 1 },
			ShellsPerShot = 1,
			ViewmodelFlash = { Color1 = Color3.fromRGB(255,235,170), Color2 = Color3.fromRGB(255,150,40), SmokeAfter = 3 } },
	},
}
FAMILY.revolver = {   -- Magnum
	Weld = "pistol", Bank = "revolver", Reload = "revolver",
	Cfg = copy(FAMILY.pistol.Cfg),
}
FAMILY.revolver.Cfg.FX.ShellsPerShot = 0   -- les douilles restent dans le barillet
FAMILY.sniper = {   -- Sniper
	Weld = "sniper", Bank = "bolt", Reload = "bolt",
	Cfg = {
		Autoshoot = "Delay", AutoshootHoldTime = 0.34, AutoshootCooldown = 0.60, EquipSpeed = 1.6,
		Headshot = { Enabled = true, Sound = "HeadshotSound", TextSize = 42, Pop = 0.6,
			Marker = { CrosshairPunch = 1.5, RingSize = 58, SpikeLength = 18 } },
		DynamicSpread = { Base = 0.0005, Moving = 0.030, Airborne = 0.090, PerShot = 0.020, ADS = 0 },
		Idle = { Speed = 0.70, BobY = 0.006, BobZ = 0.003, BobX = 0.002,
			RotPitch = rad(0.25), RotRoll = rad(0.16), RotYaw = rad(0.12) },
		Feel = { RecoilKickBack = 0.35, RecoilKickUp = 9, RecoilRecover = 5, CamUp = 6.0, CamSide = 0.15 },
		ADS = { AimSway = false, Enabled = true, FOV = 55, HipFOV = 70, LerpSpeed = 11,
			VMOffset = CFrame.new(-0.650, -1.200, -0.600) },
		Equip = { Overshoot = 0.08, Cock = BOLT_COCK },
		Inspect = { Enabled = true, Time = 2.3, Keyframes = INSPECT_LONG, SoundTrack = INSPECT_SOUNDS },
		FX = { Tracer = { Color = Color3.fromRGB(220,245,255), Size = Vector3.new(0.10,0.10,1), Transparency = 0.2,
				LightColor = Color3.fromRGB(180,220,255), LightBrightness = 6, EveryN = 1 },
			Shell = { Size = Vector3.new(0.16,0.16,0.6), Color = Color3.fromRGB(196,160,60), Life = 1.6 },
			ShellsPerShot = 1,
			MuzzleLight = { Color = Color3.fromRGB(200,225,255), Brightness = 4, Range = 12 },
			ViewmodelFlash = { Color1 = Color3.fromRGB(220,240,255), Color2 = Color3.fromRGB(120,170,255), SmokeAfter = 0 } },
	},
}
FAMILY.heavy = {   -- anti-matériel semi-auto : ressenti du Sniper, chargeur de fusil
	Weld = "sniper", Bank = "lmg", Reload = "rifle",
	Cfg = copy(FAMILY.sniper.Cfg),
}
FAMILY.heavy.Cfg.Equip = { Overshoot = 0.06, Cock = RIFLE_COCK }
FAMILY.heavy.Cfg.Feel = { RecoilKickBack = 0.45, RecoilKickUp = 10, RecoilRecover = 5, CamUp = 5.0, CamSide = 0.3 }
FAMILY.dmr = {   -- fusil de précision semi-auto : base fusil, précision du sniper
	Weld = "rifle", Bank = "rifle", Reload = "rifle",
	Cfg = copy(FAMILY.rifle.Cfg),
}
FAMILY.dmr.Cfg.Autoshoot = "Delay"; FAMILY.dmr.Cfg.AutoshootHoldTime = 0.25; FAMILY.dmr.Cfg.AutoshootCooldown = 0.40
FAMILY.dmr.Cfg.DynamicSpread = { Base = 0.001, Moving = 0.020, Airborne = 0.060, PerShot = 0.012, ADS = 0 }
FAMILY.dmr.Cfg.Feel = { RecoilKickBack = 0.25, RecoilKickUp = 7, RecoilRecover = 7, CamUp = 2.5, CamSide = 0.3 }
FAMILY.dmr.Cfg.FX.Tracer.EveryN = 1
FAMILY.shotgun = {   -- ShotGun
	Weld = "shotgun", Bank = "shotgun", Reload = "shell",
	Cfg = {
		Autoshoot = "Delay", AutoshootHoldTime = 0.30, AutoshootCooldown = 0.45, EquipSpeed = 1.6,
		MinSpread = 0.02, MaxSpread = 0.04, AimInaccuracyStepAmount = 0.0133,
		Headshot = { Enabled = true, Sound = "HeadshotSound", TextSize = 28, Marker = { CrosshairPunch = 1.45 } },
		DynamicSpread = { Base = 0, Moving = 0.006, Airborne = 0.020, PerShot = 0 },
		Idle = { Speed = 0.75, BobY = 0.009, BobZ = 0.004, BobX = 0.003,
			RotPitch = rad(0.38), RotRoll = rad(0.26), RotYaw = rad(0.18) },
		Feel = { RecoilKickBack = 0.35, RecoilKickUp = 6, RecoilRecover = 9, CamUp = 1.2, CamSide = 0.4 },
		ADS = { AimSway = false, Enabled = true, FOV = 60, HipFOV = 70, LerpSpeed = 11, SwayReduce = 0.6,
			VMOffset = CFrame.new(-0.550, -1.150, -0.600) * CFrame.Angles(rad(0.9), rad(-0.1), 0) },
		SnapAssist = { Enabled = false },
		Equip = { Overshoot = 0.10 },
		Inspect = { Enabled = true, Time = 2.2, Keyframes = INSPECT_LONG, SoundTrack = INSPECT_SOUNDS },
		FX = { Tracer = { Color = Color3.fromRGB(250,136,0), LightColor = Color3.new(1,1,0), LightBrightness = 1, EveryN = 1 },
			Shell = { Size = Vector3.new(0.14,0.14,0.5), Color = Color3.fromRGB(190,35,35),
				Material = Enum.Material.SmoothPlastic, Life = 1.5 },
			ShellsPerShot = 1, MuzzleLight = { Brightness = 2.5, Range = 8 } },
	},
}
FAMILY.lmg = {   -- mitrailleuse : base fusil, plus lourde
	Weld = "rifle", Bank = "lmg", Reload = "rifle",
	Cfg = copy(FAMILY.rifle.Cfg),
}
FAMILY.lmg.Cfg.Idle = { Speed = 0.55, BobY = 0.012, BobZ = 0.005, BobX = 0.004,
	RotPitch = rad(0.30), RotRoll = rad(0.35), RotYaw = rad(0.22) }
FAMILY.lmg.Cfg.Feel = { RecoilKickBack = 0.07, RecoilKickUp = 2, RecoilRecover = 16, CamUp = 0.25, CamSide = 0.4 }
FAMILY.lmg.Cfg.DynamicSpread = { Base = 0.010, Moving = 0.022, PerShot = 0.002, Max = 0.045 }
FAMILY.lmg.Cfg.Equip = { Overshoot = 0.05, Cock = RIFLE_COCK }
FAMILY.lmg.Cfg.AutoshootCooldown = 0.25; FAMILY.lmg.Cfg.AutoshootBurstTime = 0.90
FAMILY.lmg.Cfg.FX.Tracer.EveryN = 4; FAMILY.lmg.Cfg.FX.ShellsPerShot = 1
FAMILY.rocket = {   -- RPG
	Weld = "rifle", Bank = "rocket", Reload = "rocket",
	Cfg = {
		Autoshoot = "Simple", EquipSpeed = 1.6, CritThreshold = 100,
		AutoshootCooldown = 0.80, AutoshootBurstTime = 0.20,
		Headshot = { Enabled = false },
		DynamicSpread = { Enabled = false },
		Idle = { Speed = 0.60, BobY = 0.010, BobZ = 0.005, BobX = 0.0035,
			RotPitch = rad(0.40), RotRoll = rad(0.30), RotYaw = rad(0.20) },
		Feel = { RecoilKickBack = 0.55, RecoilKickUp = 10, RecoilRecover = 4, CamUp = 2.2, CamSide = 0.6 },
		ADS = { AimSway = false, Enabled = true, FOV = 62, HipFOV = 70, LerpSpeed = 9,
			VMOffset = CFrame.new(-0.650, -1.138, -0.600) * CFrame.Angles(rad(-0.1), rad(-1.8), 0),
			Recoil = { Back = 0.18, Side = 0, Up = 0.0, Decay = 9, Max = 0.35 } },
		Equip = { Overshoot = 0.06 },
		Inspect = { Enabled = true, Time = 2.2, Keyframes = INSPECT_LONG, SoundTrack = INSPECT_SOUNDS },
		FX = { FireFOVKick = 1.4, ShellsPerShot = 0,
			MuzzleLight = { Color = Color3.fromRGB(255,170,90), Brightness = 6, Range = 16, Life = 0.10 },
			ViewmodelFlash = { Color1 = Color3.fromRGB(255,235,170), Color2 = Color3.fromRGB(255,120,30), SmokeAfter = 1 } },
		Rocket = {
			ReloadProp = { Enabled = true,
				HandOffset = CFrame.new(0.000, -1.250, -0.600) * CFrame.Angles(rad(-192.0), 0, 0),
				SeatOffset = CFrame.new(-0.125, -2.150, 0.800) * CFrame.Angles(rad(154.0), rad(-20.0), 0),
				SeatAt = 0.82 },
			Enabled = true, Speed = 200, Gravity = 0, MaxLife = 6, ArmTime = 0.01,
			MissileModelName = "Part", MissileName = "Missile", BoosterName = "Booster",
			MissileOrient = CFrame.Angles(80, 0, 0),
			Explosion = { Radius = 30, MaxDamage = 200, MinDamage = 200, RequireLineOfSight = true, SelfDamage = false,
				Color = Color3.fromRGB(255,140,40), Size = 14, Sound = "Explosion", Shake = 1.0 },
			Booster = { Color1 = Color3.fromRGB(255,235,170), Color2 = Color3.fromRGB(255,120,30),
				Size = 1.6, LightColor = Color3.fromRGB(255,150,60), LightBrightness = 4, LightRange = 10 },
		},
	},
}

-- ════════════════════════════════════════════════════════════
-- 🔁 RECHARGEMENTS (normal + à vide quand c'est utile)
-- ════════════════════════════════════════════════════════════
local function reloadFor(kind, S)
	local T = S.Reload or 2.4
	if kind == "rifle" then
		return {
			Style = "Keyframe", Time = T * 0.85,
			SoundTrack = { { t = 0.16, name = "MagOut" }, { t = 0.36, name = "MagDrop" }, { t = 0.72, name = "MagIn" } },
			Keyframes = RIFLE_TAC_KEYS,
			-- 🆕 À VIDE : même geste + la culasse tirée à la fin (ton reload AK complet)
			Empty = {
				Style = "Keyframe", Time = T,
				SoundTrack = { { t = 0.14, name = "MagOut" }, { t = 0.31, name = "MagDrop" },
					{ t = 0.61, name = "MagIn" }, { t = 0.89, name = "Bolt" } },
				Keyframes = RIFLE_KEYS,
			},
		}
	elseif kind == "pistol" then
		return {
			Style = "Keyframe", Time = T * 0.85,
			SoundTrack = { { t = 0.14, name = "MagOut" }, { t = 0.36, name = "MagDrop" }, { t = 0.78, name = "MagIn" } },
			Keyframes = PISTOL_TAC_KEYS,
			Empty = {
				Style = "Keyframe", Time = T,
				SoundTrack = { { t = 0.13, name = "MagOut" }, { t = 0.33, name = "MagDrop" },
					{ t = 0.71, name = "MagIn" }, { t = 0.84, name = "Slide" } },
				Keyframes = PISTOL_KEYS,
			},
		}
	elseif kind == "revolver" then
		return {
			Style = "Keyframe", Time = T,
			SoundTrack = { { t = 0.12, name = "CylOut" }, { t = 0.30, name = "Eject" },
				{ t = 0.62, name = "BulletsIn" }, { t = 0.84, name = "CylIn" } },
			Keyframes = PISTOL_KEYS,
		}
	elseif kind == "bolt" then
		return {
			Style = "Keyframe", Time = T,
			SoundTrack = { { t = 0.12, name = "BoltLift" }, { t = 0.24, name = "BoltBack" },
				{ t = 0.50, name = "RoundIn" }, { t = 0.65, name = "BoltFwd" }, { t = 0.78, name = "BoltLock" } },
			Keyframes = BOLT_KEYS,
		}
	elseif kind == "rocket" then
		return {
			Style = "Keyframe", Time = T,
			SoundTrack = { { t = 0.22, name = "RocketGrab" }, { t = 0.76, name = "RocketIn" }, { t = 0.90, name = "Lock" } },
			Keyframes = ROCKET_KEYS,
		}
	else   -- "shell" : cartouche par cartouche (ton ShotGun)
		return {
			Style = "Shell", TimePerShell = T,
			GunPose  = CFrame.new(-0.15, -0.08, 0.20) * CFrame.Angles(rad(-14), rad(12), 0),
			HandDown = CFrame.new(0.12, -0.85, 0.20) * CFrame.Angles(rad(40), 0, 0),
			HandPort = CFrame.new(0, -0.20, 0.05) * CFrame.Angles(rad(10), 0, 0),
			Rack = 0.12,
		}
	end
end

-- ════════════════════════════════════════════════════════════
-- 🧩 LES 15 TYPES
-- ════════════════════════════════════════════════════════════
--   Family = animations / ressenti   FireMode = logique de tir
GunTypes.Types = {
	PISTOL   = { Family = "pistol",   FireMode = "Semi", Label = "Pistolet" },
	MPISTOL  = { Family = "pistol",   FireMode = "Auto", Label = "Pistolet automatique" },
	REVOLVER = { Family = "revolver", FireMode = "Semi", Label = "Revolver" },
	SMG      = { Family = "smg",      FireMode = "Auto", Label = "SMG" },
	AR       = { Family = "rifle",    FireMode = "Auto", Label = "Fusil d'assaut" },
	BURST    = { Family = "rifle",    FireMode = "Burst", Label = "Fusil d'assaut (rafale)" },
	BATTLE   = { Family = "rifle",    FireMode = "Auto", Label = "Fusil de combat",
		Over = { Feel = { RecoilKickBack = 0.08, RecoilKickUp = 5, RecoilRecover = 6, CamUp = 0.8, CamSide = 0.3 } } },
	DMR      = { Family = "dmr",      FireMode = "Semi", Label = "Fusil de précision (DMR)" },
	SNIPER   = { Family = "sniper",   FireMode = "Semi", Label = "Sniper à verrou" },
	AMR      = { Family = "heavy",    FireMode = "Semi", Label = "Anti-matériel" },
	PUMP     = { Family = "shotgun",  FireMode = "Semi", Label = "Fusil à pompe", Pump = true },
	SEMISG   = { Family = "shotgun",  FireMode = "Semi", Label = "Fusil à pompe semi-auto" },
	AUTOSG   = { Family = "shotgun",  FireMode = "Auto", Label = "Fusil à pompe automatique", ReloadKind = "rifle", Bank = "rifle" },
	LMG      = { Family = "lmg",      FireMode = "Auto", Label = "Mitrailleuse" },
	LAUNCHER = { Family = "rocket",   FireMode = "Semi", Label = "Lance-roquette", Explosive = true },
}

-- ════════════════════════════════════════════════════════════
-- 🎯 VISEURS (FOV + sensibilité réduite en visée)
-- ════════════════════════════════════════════════════════════
--   Overlay = vraie lunette (cache l'arme et les bras, comme ton Sniper)
GunTypes.Sights = {
	Iron     = { ADS = { SensitivityScale = 0.75 } },                              -- FOV du type
	RedDot   = { ADS = { FOV = 56, SensitivityScale = 0.68 } },
	Holo     = { ADS = { FOV = 55, SensitivityScale = 0.66 } },
	X2       = { ADS = { FOV = 42, SensitivityScale = 0.48 } },
	X3       = { ADS = { FOV = 34, SensitivityScale = 0.40 } },
	X4       = { ADS = { Scope = true, ScopeFOV = 30, SensitivityScale = 0.32 } },
	Sniper   = { ADS = { Scope = true, ScopeFOV = 22, SensitivityScale = 0.22 } },
	Launcher = { ADS = { FOV = 55, SensitivityScale = 0.6 } },
}

-- ════════════════════════════════════════════════════════════
-- API
-- ════════════════════════════════════════════════════════════
local function statsOf(tool)
	local m = tool:WaitForChild("Stats", 10)
	assert(m, "[GunTypes] " .. tool.Name .. " : ModuleScript Stats introuvable")
	return require(m)
end
local function typeOf(S)
	return GunTypes.Types[S.Type] or GunTypes.Types.AR
end
GunTypes.StatsOf, GunTypes.TypeOf = statsOf, typeOf

function GunTypes.ReloadKind(S)
	local T = typeOf(S)
	return T.ReloadKind or FAMILY[T.Family].Reload
end

-- 👉 CONFIG CLIENT complet (pour AnimLive.Setup / WeaponController)
function GunTypes.Client(tool)
	local S = statsOf(tool)
	local T = typeOf(S)
	local F = FAMILY[T.Family]
	local cfg = copy(F.Cfg)
	if T.Over then merge(cfg, T.Over) end
	cfg.Damage, cfg.FireRate = S.Damage, S.FireRate
	cfg.ClipSize, cfg.SpareAmmo = S.ClipSize, S.SpareAmmo
	cfg.Pellets, cfg.Range = S.Pellets or 1, S.Range or 1000
	cfg.FireMode = S.FireMode or T.FireMode
	cfg.BurstCount, cfg.BurstDelay = S.BurstCount, S.BurstDelay
	cfg.Headshot = cfg.Headshot or {}
	if cfg.Headshot.Enabled ~= false then cfg.Headshot.Multiplier = S.Headshot or 2 end
	cfg.Reload = reloadFor(GunTypes.ReloadKind(S), S)
	if T.Pump then
		-- la pompe doit tenir entre deux tirs (comme ton ShotGun)
		local pt = math.clamp((S.FireRate or 0.6) - 0.16, 0.2, 0.42)
		cfg.Reload.PumpAfterShot = { Delay = 0.06, Time = pt,
			Grab = CFrame.new(0.10, -0.45, 0.40) * CFrame.Angles(rad(30), 0, 0), Back = 0.30,
			Sound = "Pump", SoundForward = "PumpFwd" }
	end
	if (S.Pellets or 1) > 1 and T.Family ~= "shotgun" then
		cfg.MinSpread, cfg.MaxSpread = 0.02, 0.035      -- revolver à plombs (Raging Judge)
	end
	if T.Explosive and cfg.Rocket then
		cfg.Rocket.Explosion.MaxDamage, cfg.Rocket.Explosion.MinDamage = S.Damage, S.Damage
	end
	-- 🎯 viseur
	local SG = GunTypes.Sights[S.Sight or "Iron"] or GunTypes.Sights.Iron
	merge(cfg.ADS, SG.ADS)
	if S.ADS then merge(cfg.ADS, S.ADS) end
	-- 🔒 le serveur compte les munitions de ces armes : il doit savoir quand on recharge
	cfg.ServerAmmo = not T.Explosive
	cfg.Sounds = { Fire = "FireSound", Reload = "Reload", Equip = "EquipSound" }
	if S.Client then merge(cfg, S.Client) end   -- réglage fin par arme (optionnel)
	-- 🎬 [NewGunsAnim v3] arme ANIMÉE : les vraies animations jouent l'image et le son,
	-- le contrôleur garde la logique (durées = celles des animations)
	local animSet = tool:GetAttribute("GunAnimSet")
	if animSet then
		local okC, AC = pcall(function() return require(script.Parent:WaitForChild("GunAnimConfig", 5)) end)
		if okC and AC and AC.Enabled(animSet) then
			local D = AC.Durations[animSet] or {}
			if cfg.Reload then
				cfg.Reload.SoundTrack = {}
				cfg.Reload.Time = D.ReloadTac or cfg.Reload.Time
				if cfg.Reload.Empty then
					cfg.Reload.Empty.SoundTrack = {}
					cfg.Reload.Empty.Time = D.ReloadEmpty or cfg.Reload.Empty.Time
				end
			end
			-- les poses « bras » du contrôleur restent à zéro : c'est l'animation qui bouge tout
			local NOPOSE = { { t = 0, r = CFrame.new(), l = CFrame.new() }, { t = 1, r = CFrame.new(), l = CFrame.new() } }
			if cfg.Equip then cfg.Equip.Cock = nil end
			-- [NewGunsAnim v3] 🔁 clanche après CHAQUE tir (Barrett) : on réutilise le verrou du contrôleur
			-- (tir bloqué pendant le geste, douille sortie quand la culasse recule). Réglages : GunAnimConfig ▸ C.Cycle
			local CY = AC.Cycle and AC.Cycle[animSet]
			if CY and cfg.Equip then
				cfg.Equip.Cock = {
					Enabled = false,              -- pas d'ancienne clanche à la sortie, ni après un rechargement à vide
					AfterShot = true, AfterShotDelay = CY.Delay or 0.3, AfterShotTime = CY.Time or 1.2,
					Keyframes = NOPOSE, GunTrack = {}, SoundTrack = {}, PartKeys = nil, MagTrack = nil,
					ShellTrack = { { t = CY.ShellAt or 0.45 } },
				}
				cfg.FX = cfg.FX or {}
				cfg.FX.ShellOnCock = true
			end
			-- [NewGunsAnim v3] 🔍 inspection (touche V) : l'animation « Inspect » de l'arme
			cfg.Inspect = cfg.Inspect or {}
			cfg.Inspect.Enabled = true
			cfg.Inspect.FirstPersonOnly = false
			cfg.Inspect.BlockFire = false
			cfg.Inspect.Time = D.Inspect or cfg.Inspect.Time or 3
			cfg.Inspect.Keyframes = NOPOSE
			cfg.Inspect.GunTrack = {}
			cfg.Inspect.SoundTrack, cfg.Inspect.PartKeys, cfg.Inspect.MagTrack, cfg.Inspect.ShellTrack = {}, nil, nil, nil
			cfg.Parts = {}
			cfg.FirePartKeys = nil
			-- [NewGunsAnim v3] recul de la CAMÉRA propre à chaque arme animée : la vue monte à peine,
			-- le recul se voit surtout dans l'animation (l'arme part vers l'arrière)
			local RC = AC.Recoil and AC.Recoil[animSet]
			if RC and cfg.Feel then merge(cfg.Feel, RC) end
			cfg.GunAnimSet = animSet
		end
	end
	return cfg
end

-- 👉 BRAS (Script weld)
function GunTypes.Weld(tool)
	local S = statsOf(tool)
	local F = FAMILY[typeOf(S).Family]
	local w = WELDS[F.Weld] or WELDS.rifle
	return { Left = w.Left, Right = w.Right }
end

-- 👉 SONS DU HANDLE (créés par le SERVEUR → tout le monde les entend)
local function bankSound(path)
	local node = ReplicatedStorage:FindFirstChild("WeaponSounds")
	for part in string.gmatch(path, "[^/]+") do
		node = node and node:FindFirstChild(part)
	end
	return (node and node:IsA("Sound")) and node or nil
end
local function putSound(handle, name, spec)
	if type(spec) == "string" then
		if string.find(spec, "^rbxasset") or string.find(spec, "^http") then
			spec = { Id = spec }
		else
			local src = bankSound(spec)
			if not src then return end
			local s = handle:FindFirstChild(name)
			if s and s:IsA("Sound") and s.SoundId == src.SoundId then return end
			if s then s:Destroy() end
			s = src:Clone(); s.Name = name; s.Playing = false; s.Looped = false
			s:SetAttribute("GunTypes", true)
			s.Parent = handle
			return
		end
	end
	if type(spec) ~= "table" or not spec.Id then return end
	local s = handle:FindFirstChild(name)
	if not (s and s:IsA("Sound")) then
		s = Instance.new("Sound"); s.Name = name
		s.RollOffMinDistance = 10; s.RollOffMaxDistance = spec.MaxDistance or 10000
		s:SetAttribute("GunTypes", true)
		s.Parent = handle
	end
	s.SoundId = spec.Id
	s.Volume = spec.Volume or 0.5
	s.PlaybackSpeed = spec.Speed or 1
end
function GunTypes.EnsureSounds(tool, S)
	local handle = tool:FindFirstChild("Handle"); if not handle then return end
	local T = typeOf(S)
	local F = FAMILY[T.Family]
	local snd = S.Sounds or {}
	putSound(handle, "FireSound", snd.Fire or GunTypes.FireSounds[S.Fire or "AK"])
	local rk = GunTypes.ReloadKind(S)
	local rs = (T.Family == "shotgun" and rk == "shell") and RELOAD_SOUND.shotgun
		or (rk == "rocket" and RELOAD_SOUND.rocket)
		or ((rk == "pistol" or rk == "revolver") and RELOAD_SOUND.pistol) or RELOAD_SOUND.rifle
	putSound(handle, "Reload", snd.Reload or rs)
	putSound(handle, "EquipSound", snd.Equip or BASE_SOUNDS.EquipSound)
	putSound(handle, "Tick", snd.Tick or BASE_SOUNDS.Tick)
	local bankName = T.Bank or F.Bank
	if bankName == "rifle" and S.Fire == "AK" then bankName = "rifleAK" end
	local names = {}
	for k, v in pairs(BANK.common) do names[k] = v end
	for k, v in pairs(BANK[bankName] or {}) do names[k] = v end
	if F.Weld == "sniper" and T.Family == "sniper" then
		for k, v in pairs(BANK.bolt) do names[k] = v end
	end
	if bankName == "pistol" and PISTOL_MAG_IN[tool.Name] then names.MagIn = PISTOL_MAG_IN[tool.Name] end
	for name, path in pairs(names) do
		putSound(handle, name, snd[name] or path)
	end
	for name, spec in pairs(snd) do   -- sons en plus déclarés dans Stats
		if names[name] == nil and name ~= "Fire" and name ~= "Reload" and name ~= "Equip" and name ~= "Tick" then
			putSound(handle, name, spec)
		end
	end
end

-- 👉 CONFIG SERVEUR (+ munitions vérifiées par le serveur)
function GunTypes.Server(tool)
	local S = statsOf(tool)
	local T = typeOf(S)
	local rk = GunTypes.ReloadKind(S)
	local cfg = {
		MaxDamage = S.Damage, FireRate = S.FireRate, Range = S.Range or 1000,
		Pellets = S.Pellets or 1, HeadshotMultiplier = (T.Explosive and 1) or S.Headshot or 2,
	}
	if T.Explosive then
		cfg.Explosive = true
		cfg.Flash = { Color1 = Color3.fromRGB(255,235,170), Color2 = Color3.fromRGB(255,110,30), Size = 3.0, SpreadAngle = 26 }
		cfg.Smoke = "Barrel"
	else
		local rt = S.Reload or 2.4
		cfg.ServerAmmo = {
			ClipSize = S.ClipSize, SpareAmmo = S.SpareAmmo,
			Style = (rk == "shell") and "Shell" or "Mag",
			-- le rechargement tactique est le plus court des deux
			ReloadTime = ((rk == "rifle" or rk == "pistol") and rt * 0.85) or rt,
			TimePerShell = rt,
		}
	end
	return cfg
end

function GunTypes.ServerSetup(tool)
	local S = statsOf(tool)
	local ok, err = pcall(GunTypes.EnsureSounds, tool, S)
	if not ok then warn("[GunTypes] sons de " .. tool.Name .. " : " .. tostring(err)) end
	local WeaponServer = require(ReplicatedStorage:WaitForChild("WeaponSystem"):WaitForChild("WeaponServer"))
	WeaponServer.Setup(tool, GunTypes.Server(tool))
end

return GunTypes
