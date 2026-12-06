-- 🎬 GunAnimConfig — réglages des armes animées   [NewGunsAnim v3]
-- 👉 SEUL fichier à modifier : Ids d'animation publiés, sons, secousse du Barrett.
local RS = game:GetService("ReplicatedStorage")
local C = {}

-- ═══ 1) IDS D'ANIMATION PUBLIÉS ═══
-- Dans Studio, tout marche SANS Id (les KeyframeSequences de WeaponSystem ▸ GunAnims sont utilisées).
-- Pour le VRAI jeu : publie chaque KeyframeSequence (clic droit ▸ Save to Roblox / Animation Editor ▸ Publish)
-- et colle son numéro ici. Tant qu'une arme n'a pas ses Ids « FP_Idle » et « TP_Idle », elle garde l'ancienne prise.
C.Ids = {
	HoneyBadger = {
		FP_Idle = "",   -- HoneyBadger_FP_Idle
		FP_Walk = "",   -- HoneyBadger_FP_Walk
		FP_Sprint = "",   -- HoneyBadger_FP_Sprint
		FP_EquipFirst = "",   -- HoneyBadger_FP_EquipFirst
		FP_Equip = "",   -- HoneyBadger_FP_Equip
		FP_Unequip = "",   -- HoneyBadger_FP_Unequip
		FP_FireHip = "",   -- HoneyBadger_FP_FireHip
		FP_FireADS = "",   -- HoneyBadger_FP_FireADS
		FP_ADSIn = "",   -- HoneyBadger_FP_ADSIn
		FP_ADSOut = "",   -- HoneyBadger_FP_ADSOut
		FP_ReloadTac = "",   -- HoneyBadger_FP_ReloadTac
		FP_ReloadEmpty = "",   -- HoneyBadger_FP_ReloadEmpty
		FP_Inspect = "",   -- HoneyBadger_FP_Inspect
		FP_DryFire = "",   -- HoneyBadger_FP_DryFire
		TP_Idle = "",   -- HoneyBadger_TP_Idle
		TP_Walk = "",   -- HoneyBadger_TP_Walk
		TP_Sprint = "",   -- HoneyBadger_TP_Sprint
		TP_EquipFirst = "",   -- HoneyBadger_TP_EquipFirst
		TP_Equip = "",   -- HoneyBadger_TP_Equip
		TP_Unequip = "",   -- HoneyBadger_TP_Unequip
		TP_FireHip = "",   -- HoneyBadger_TP_FireHip
		TP_FireADS = "",   -- HoneyBadger_TP_FireADS
		TP_ADSIn = "",   -- HoneyBadger_TP_ADSIn
		TP_ADSOut = "",   -- HoneyBadger_TP_ADSOut
		TP_ReloadTac = "",   -- HoneyBadger_TP_ReloadTac
		TP_ReloadEmpty = "",   -- HoneyBadger_TP_ReloadEmpty
		TP_Inspect = "",   -- HoneyBadger_TP_Inspect
		TP_DryFire = "",   -- HoneyBadger_TP_DryFire
		TP_AimIdle = "",   -- HoneyBadger_TP_AimIdle
	},
	Barrett = {
		FP_Idle = "",   -- Barrett_FP_Idle
		FP_Walk = "",   -- Barrett_FP_Walk
		FP_Sprint = "",   -- Barrett_FP_Sprint
		FP_EquipFirst = "",   -- Barrett_FP_EquipFirst
		FP_Equip = "",   -- Barrett_FP_Equip
		FP_Unequip = "",   -- Barrett_FP_Unequip
		FP_FireHip = "",   -- Barrett_FP_FireHip
		FP_FireADS = "",   -- Barrett_FP_FireADS
		FP_ADSIn = "",   -- Barrett_FP_ADSIn
		FP_ADSOut = "",   -- Barrett_FP_ADSOut
		FP_ReloadTac = "",   -- Barrett_FP_ReloadTac
		FP_ReloadEmpty = "",   -- Barrett_FP_ReloadEmpty
		FP_Inspect = "",   -- Barrett_FP_Inspect
		FP_DryFire = "",   -- Barrett_FP_DryFire
		FP_Cycle = "",   -- Barrett_FP_Cycle
		TP_Idle = "",   -- Barrett_TP_Idle
		TP_Walk = "",   -- Barrett_TP_Walk
		TP_Sprint = "",   -- Barrett_TP_Sprint
		TP_EquipFirst = "",   -- Barrett_TP_EquipFirst
		TP_Equip = "",   -- Barrett_TP_Equip
		TP_Unequip = "",   -- Barrett_TP_Unequip
		TP_FireHip = "",   -- Barrett_TP_FireHip
		TP_FireADS = "",   -- Barrett_TP_FireADS
		TP_ADSIn = "",   -- Barrett_TP_ADSIn
		TP_ADSOut = "",   -- Barrett_TP_ADSOut
		TP_ReloadTac = "",   -- Barrett_TP_ReloadTac
		TP_ReloadEmpty = "",   -- Barrett_TP_ReloadEmpty
		TP_Inspect = "",   -- Barrett_TP_Inspect
		TP_DryFire = "",   -- Barrett_TP_DryFire
		TP_AimIdle = "",   -- Barrett_TP_AimIdle
		TP_Cycle = "",   -- Barrett_TP_Cycle
	},
	Mk47 = {
		FP_Idle = "",   -- Mk47_FP_Idle
		FP_Walk = "",   -- Mk47_FP_Walk
		FP_Sprint = "",   -- Mk47_FP_Sprint
		FP_EquipFirst = "",   -- Mk47_FP_EquipFirst
		FP_Equip = "",   -- Mk47_FP_Equip
		FP_Unequip = "",   -- Mk47_FP_Unequip
		FP_FireHip = "",   -- Mk47_FP_FireHip
		FP_FireADS = "",   -- Mk47_FP_FireADS
		FP_ADSIn = "",   -- Mk47_FP_ADSIn
		FP_ADSOut = "",   -- Mk47_FP_ADSOut
		FP_ReloadTac = "",   -- Mk47_FP_ReloadTac
		FP_ReloadEmpty = "",   -- Mk47_FP_ReloadEmpty
		FP_Inspect = "",   -- Mk47_FP_Inspect
		FP_DryFire = "",   -- Mk47_FP_DryFire
		TP_Idle = "",   -- Mk47_TP_Idle
		TP_Walk = "",   -- Mk47_TP_Walk
		TP_Sprint = "",   -- Mk47_TP_Sprint
		TP_EquipFirst = "",   -- Mk47_TP_EquipFirst
		TP_Equip = "",   -- Mk47_TP_Equip
		TP_Unequip = "",   -- Mk47_TP_Unequip
		TP_FireHip = "",   -- Mk47_TP_FireHip
		TP_FireADS = "",   -- Mk47_TP_FireADS
		TP_ADSIn = "",   -- Mk47_TP_ADSIn
		TP_ADSOut = "",   -- Mk47_TP_ADSOut
		TP_ReloadTac = "",   -- Mk47_TP_ReloadTac
		TP_ReloadEmpty = "",   -- Mk47_TP_ReloadEmpty
		TP_Inspect = "",   -- Mk47_TP_Inspect
		TP_DryFire = "",   -- Mk47_TP_DryFire
		TP_AimIdle = "",   -- Mk47_TP_AimIdle
	},
}

-- ═══ 2) SONS PAR REPÈRE (KeyframeMarker) ═══
-- Path = son de ta banque ReplicatedStorage ▸ WeaponSounds (ou Id = "rbxassetid://…")
-- Volume, Speed (vitesse/hauteur), Random = variation aléatoire de hauteur (0.04 = ±4 %)
C.Sounds = {
	HoneyBadger = {
		MagOut        = { Path = "Mags/M4A1 Mag Out", Volume = 0.50, Speed = 1.05, Random = 0.04 },
		MagDrop       = { Path = "Mags/BCM Mag Drop", Volume = 0.45, Speed = 1.00, Random = 0.04 },
		MagIn         = { Path = "Mags/New M4A1 Mag In", Volume = 0.55, Speed = 1.05, Random = 0.04 },
		MagTap        = { Path = "Clicks/Gun Grab Hard Grabs 6 (SFX)", Volume = 0.25, Speed = 1.15, Random = 0.04 },
		MagPouch      = { Path = "Character/Cloth Movement SFX", Volume = 0.30, Speed = 1.10, Random = 0.04 },
		ChargePull    = { Path = "Bolts/MP5 Bolt Back", Volume = 0.50, Speed = 1.05, Random = 0.04 },
		ChargeRelease = { Path = "Bolts/MP5 Bolt Release", Volume = 0.55, Speed = 1.05, Random = 0.04 },
		BoltRelease   = { Path = "Bolts/MP5 Bolt Release", Volume = 0.55, Speed = 1.10, Random = 0.04 },
		Selector      = { Path = "Clicks/Gun Grab Hard Grabs 6 (SFX)", Volume = 0.18, Speed = 1.60, Random = 0.04 },
		Equip         = { Path = "Character/Cloth Movement SFX", Volume = 0.35, Speed = 1.10, Random = 0.04 },
		Inspect       = { Path = "Character/Cloth Movement SFX", Volume = 0.30, Speed = 1.00, Random = 0.04 },
		AimIn         = { Path = "Character/Cloth Movement SFX", Volume = 0.12, Speed = 1.30, Random = 0.04 },
		AimOut        = { Path = "Character/Cloth Movement SFX", Volume = 0.10, Speed = 1.30, Random = 0.04 },
		DryFire       = { Path = "Clicks/revolver hammer", Volume = 0.40, Speed = 1.40, Random = 0.04 },
		Unequip       = { Path = "Character/Cloth Movement SFX", Volume = 0.25, Speed = 1.20, Random = 0.04 },
	},
	Mk47 = {
		MagOut        = { Path = "Mags/AKM Mag Out", Volume = 0.55, Speed = 1.00, Random = 0.04 },
		MagDrop       = { Path = "Mags/BCM Mag Drop", Volume = 0.45, Speed = 0.95, Random = 0.04 },
		MagIn         = { Path = "Mags/AKM Mag In", Volume = 0.60, Speed = 1.00, Random = 0.04 },
		MagTap        = { Path = "Clicks/Gun Grab Hard Grabs 6 (SFX)", Volume = 0.30, Speed = 1.05, Random = 0.04 },
		MagPouch      = { Path = "Character/Cloth Movement SFX", Volume = 0.30, Speed = 1.05, Random = 0.04 },
		ChargePull    = { Path = "Bolts/ak74_bolt_back_new", Volume = 0.55, Speed = 1.00, Random = 0.04 },
		ChargeRelease = { Path = "Bolts/AKM Bolt Back", Volume = 0.50, Speed = 1.10, Random = 0.04 },
		Equip         = { Path = "Character/Cloth Movement SFX", Volume = 0.35, Speed = 1.05, Random = 0.04 },
		Inspect       = { Path = "Character/Cloth Movement SFX", Volume = 0.30, Speed = 1.00, Random = 0.04 },
		AimIn         = { Path = "Character/Cloth Movement SFX", Volume = 0.12, Speed = 1.25, Random = 0.04 },
		AimOut        = { Path = "Character/Cloth Movement SFX", Volume = 0.10, Speed = 1.25, Random = 0.04 },
		DryFire       = { Path = "Clicks/revolver hammer", Volume = 0.40, Speed = 1.30, Random = 0.04 },
		Unequip       = { Path = "Character/Cloth Movement SFX", Volume = 0.25, Speed = 1.15, Random = 0.04 },
	},
	Barrett = {
		MagRelease    = { Path = "Clicks/Gun Grab Hard Grabs 6 (SFX)", Volume = 0.30, Speed = 0.85, Random = 0.04 },
		MagOut        = { Path = "Mags/AKM Mag Out", Volume = 0.60, Speed = 0.82, Random = 0.04 },
		MagDrop       = { Path = "Mags/Ammo Rounds Drop 2 (SFX)", Volume = 0.50, Speed = 0.85, Random = 0.04 },
		MagIn         = { Path = "Mags/MAG pick up", Volume = 0.65, Speed = 0.90, Random = 0.04 },
		MagTap        = { Path = "Clicks/Gun Grab Hard Grabs 6 (SFX)", Volume = 0.40, Speed = 0.85, Random = 0.04 },
		MagPouch      = { Path = "Character/Cloth Movement SFX", Volume = 0.35, Speed = 0.95, Random = 0.04 },
		ChargePull    = { Path = "Bolts/AKM Bolt Back", Volume = 0.65, Speed = 0.78, Random = 0.04 },
		ChargeRelease = { Path = "Bolts/Kar98_foley_reload_dry_bolt_close_01", Volume = 0.70, Speed = 0.85, Random = 0.04 },
		Heavy         = { Path = "Character/Cloth Movement SFX", Volume = 0.40, Speed = 0.85, Random = 0.04 },
		Equip         = { Path = "Character/Cloth Movement SFX", Volume = 0.40, Speed = 0.90, Random = 0.04 },
		Inspect       = { Path = "Character/Cloth Movement SFX", Volume = 0.35, Speed = 0.90, Random = 0.04 },
		AimIn         = { Path = "Character/Cloth Movement SFX", Volume = 0.15, Speed = 1.10, Random = 0.04 },
		AimOut        = { Path = "Character/Cloth Movement SFX", Volume = 0.12, Speed = 1.10, Random = 0.04 },
		DryFire       = { Path = "Clicks/revolver hammer", Volume = 0.45, Speed = 1.00, Random = 0.04 },
		Unequip       = { Path = "Character/Cloth Movement SFX", Volume = 0.30, Speed = 1.00, Random = 0.04 },
	},
}

-- ═══ 3) PAR ARME ═══
-- BoltTravel : culasse ouverte après le dernier coup (studs) · Dot : point rouge (repère du Handle)
-- Shake : secousse caméra au tir en 1re personne (degrés) · ShakeDecay : vitesse de retour
C.Guns = {
	HoneyBadger = { BoltTravel = 0.4526 },
	Barrett = { Shake = 1.6, ShakeDecay = 9 },
	Mk47 = { Dot = Vector3.new(-0.0022, 0.9578, -0.9621) },
}
-- durées des animations (secondes) : la logique du jeu (rechargement, inspection) les suit
C.Durations = {
	HoneyBadger = { EquipFirst = 1.25, Equip = 0.45, ReloadTac = 2, ReloadEmpty = 2.5, Inspect = 3.2 },
	Barrett = { EquipFirst = 2.7, Equip = 0.8, ReloadTac = 4.4, ReloadEmpty = 5.5, Inspect = 4, Cycle = 1.2 },
	Mk47 = { EquipFirst = 1.4, Equip = 0.55, ReloadTac = 2.4, ReloadEmpty = 2.9, Inspect = 3.4 },
}

-- 🎯 RECUL DE LA CAMÉRA à chaque tir (degrés) : CamUp = la vue monte, CamSide = gauche/droite au hasard
-- (le gros du recul est dans l'animation : l'arme part vers l'ARRIÈRE, chaque arme à sa façon)
C.Recoil = {
	HoneyBadger = { CamUp = 0.15, CamSide = 0.12 },
	Mk47 = { CamUp = 0.22, CamSide = 0.18 },
	Barrett = { CamUp = 0.9, CamSide = 0.3 },
}
-- 🔁 BARRETT : la clanche entre CHAQUE tir (comme un verrou). Pendant le geste on ne peut pas tirer.
--    Delay = attente après le coup avant que la main parte (s) · Time = durée du geste (s)
--    ShellAt = moment où la douille sort (0 = début du geste, 1 = fin) · cadence réelle ≈ Delay + Time
C.Cycle = { Barrett = { Delay = 0.3, Time = 1.2, ShellAt = 0.44 } }
C.SprintSpeed = 19   -- au-dessus : animation de course

-- ═══ (interne) repères du rig, identiques à ceux des animations ═══
C.BR = CFrame.new(-1, -0.2, 0.35, 0.965926, 0, -0.258819, 0.258819, 6.12323e-17, 0.965926, 1.58481e-17, -1, 5.91459e-17)
C.BL = CFrame.new(-0.1, 1.25, 0.6, 6.03021e-17, 0.984808, 0.173648, -0.34202, -0.163176, 0.925417, 0.939693, -0.0593912, 0.336824)
C.FP_GW = CFrame.new(0, -1.15, 0, 1, 0, 0, 0, 0, 1, 0, -1, 0)
C.RG_C0 = CFrame.new(0, -1, 0, 1, 0, 0, 0, 0, 1, 0, -1, 0)
C.AnimNames = { FP = { "Idle", "Walk", "Sprint", "EquipFirst", "Equip", "Unequip", "FireHip", "FireADS", "ADSIn", "ADSOut", "ReloadTac", "ReloadEmpty", "Inspect", "DryFire", "Cycle" }, TP = { "Idle", "Walk", "Sprint", "EquipFirst", "Equip", "Unequip", "FireHip", "FireADS", "ADSIn", "ADSOut", "ReloadTac", "ReloadEmpty", "Inspect", "DryFire", "AimIdle", "Cycle" } }
C.MarkerNames = { "AimIn", "AimOut", "BoltRelease", "ChargePull", "ChargeRelease", "DryFire", "Equip", "Heavy", "Inspect", "MagDrop", "MagIn", "MagOut", "MagPouch", "MagRelease", "MagShow", "MagTap", "Selector", "ShellEject", "Unequip" }
local MARKERS = {
	HoneyBadger = {
		FP_EquipFirst = { "ChargePull", "ChargeRelease", "Equip" },
		FP_Equip = { "Equip" },
		FP_Unequip = { "Unequip" },
		FP_ADSIn = { "AimIn" },
		FP_ADSOut = { "AimOut" },
		FP_ReloadTac = { "MagDrop", "MagIn", "MagOut", "MagPouch", "MagShow", "MagTap" },
		FP_ReloadEmpty = { "BoltRelease", "MagDrop", "MagIn", "MagOut", "MagPouch", "MagShow", "MagTap" },
		FP_Inspect = { "ChargePull", "ChargeRelease", "Inspect", "Selector" },
		FP_DryFire = { "DryFire" },
		TP_EquipFirst = { "ChargePull", "ChargeRelease", "Equip" },
		TP_Equip = { "Equip" },
		TP_Unequip = { "Unequip" },
		TP_ADSIn = { "AimIn" },
		TP_ADSOut = { "AimOut" },
		TP_ReloadTac = { "MagDrop", "MagIn", "MagOut", "MagPouch", "MagShow", "MagTap" },
		TP_ReloadEmpty = { "BoltRelease", "MagDrop", "MagIn", "MagOut", "MagPouch", "MagShow", "MagTap" },
		TP_Inspect = { "ChargePull", "ChargeRelease", "Inspect", "Selector" },
		TP_DryFire = { "DryFire" },
	},
	Barrett = {
		FP_EquipFirst = { "ChargePull", "ChargeRelease", "Equip" },
		FP_Equip = { "Equip" },
		FP_Unequip = { "Unequip" },
		FP_ADSIn = { "AimIn" },
		FP_ADSOut = { "AimOut" },
		FP_ReloadTac = { "MagDrop", "MagIn", "MagOut", "MagPouch", "MagRelease", "MagShow", "MagTap" },
		FP_ReloadEmpty = { "ChargePull", "ChargeRelease", "MagDrop", "MagIn", "MagOut", "MagPouch", "MagRelease", "MagShow", "MagTap" },
		FP_Inspect = { "Heavy", "Inspect" },
		FP_DryFire = { "DryFire" },
		FP_Cycle = { "ChargePull", "ChargeRelease", "ShellEject" },
		TP_EquipFirst = { "ChargePull", "ChargeRelease", "Equip" },
		TP_Equip = { "Equip" },
		TP_Unequip = { "Unequip" },
		TP_ADSIn = { "AimIn" },
		TP_ADSOut = { "AimOut" },
		TP_ReloadTac = { "MagDrop", "MagIn", "MagOut", "MagPouch", "MagRelease", "MagShow", "MagTap" },
		TP_ReloadEmpty = { "ChargePull", "ChargeRelease", "MagDrop", "MagIn", "MagOut", "MagPouch", "MagRelease", "MagShow", "MagTap" },
		TP_Inspect = { "Heavy", "Inspect" },
		TP_DryFire = { "DryFire" },
		TP_Cycle = { "ChargePull", "ChargeRelease", "ShellEject" },
	},
	Mk47 = {
		FP_EquipFirst = { "ChargePull", "ChargeRelease", "Equip" },
		FP_Equip = { "Equip" },
		FP_Unequip = { "Unequip" },
		FP_ADSIn = { "AimIn" },
		FP_ADSOut = { "AimOut" },
		FP_ReloadTac = { "MagDrop", "MagIn", "MagOut", "MagPouch", "MagShow", "MagTap" },
		FP_ReloadEmpty = { "ChargePull", "ChargeRelease", "MagDrop", "MagIn", "MagOut", "MagPouch", "MagShow" },
		FP_Inspect = { "Inspect", "MagTap" },
		FP_DryFire = { "DryFire" },
		TP_EquipFirst = { "ChargePull", "ChargeRelease", "Equip" },
		TP_Equip = { "Equip" },
		TP_Unequip = { "Unequip" },
		TP_ADSIn = { "AimIn" },
		TP_ADSOut = { "AimOut" },
		TP_ReloadTac = { "MagDrop", "MagIn", "MagOut", "MagPouch", "MagShow", "MagTap" },
		TP_ReloadEmpty = { "ChargePull", "ChargeRelease", "MagDrop", "MagIn", "MagOut", "MagPouch", "MagShow" },
		TP_Inspect = { "Inspect", "MagTap" },
		TP_DryFire = { "DryFire" },
	},
}
function C.MarkersOf(set, key) return (MARKERS[set] and MARKERS[set][key]) or {} end
local function norm(id)
	if id == nil then return nil end
	id = tostring(id)
	if id == "" or id == "0" then return nil end
	if string.match(id, "^%d+$") then return "rbxassetid://" .. id end
	return id
end
function C.IdOf(set, key) return norm(C.Ids[set] and C.Ids[set][key]) end
function C.SoundOf(set, marker) return C.Sounds[set] and C.Sounds[set][marker] end
-- la KeyframeSequence locale (Studio) : WeaponSystem ▸ GunAnims ▸ <arme> ▸ <nom>
function C.LocalSequence(set, name)
	local f = RS:FindFirstChild("WeaponSystem") and RS.WeaponSystem:FindFirstChild("GunAnims")
	local g = f and f:FindFirstChild(set)
	local ks = g and g:FindFirstChild(name)
	return (ks and ks:IsA("KeyframeSequence")) and ks or nil
end
-- l'arme est-elle animée ? (Ids publiés, ou Studio avec les KeyframeSequences)
function C.Enabled(set)
	if not C.Ids[set] then return false end
	if C.IdOf(set, "FP_Idle") and C.IdOf(set, "TP_Idle") then return true end
	return game:GetService("RunService"):IsStudio() and C.LocalSequence(set, set .. "_TP_Idle") ~= nil
end
-- quelle arme / quelle vue pour un AnimationId (autres joueurs)
local byId = nil
function C.SetOfAnimation(id)
	if not id then return nil end
	if not byId then
		byId = {}
		for set, t in pairs(C.Ids) do
			for k, v in pairs(t) do
				local n = norm(v)
				if n then byId[n] = { set, string.sub(k, 1, 2) } end
			end
		end
	end
	local r = byId[id]
	if r then return r[1], r[2] end
	return nil
end
return C
