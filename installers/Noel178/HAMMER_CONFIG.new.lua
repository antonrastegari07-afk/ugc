--[[
	🔨 HAMMER_CONFIG — le Shockwave Hammer (dernier palier du pass de Noël, limité et numéroté)
	📍 ReplicatedStorage ▸ HAMMER_CONFIG   (ModuleScript, placé par l'installeur Noel178)

	Lu par le serveur ET par les clients (rien de secret ici : le serveur revérifie tout).
	Tout se règle ici : rebond, force, sons, textures, effets, couleurs, numéros dorés, taille.
--]]

local C = {}

C.Version = 1

-- 🕶️ Interrupteur général : false = personne ne reçoit le marteau et le rebond est coupé
C.Enabled = true

-- 🏷️ Nom dans la barre d'outils : « Shockwave Hammer #12 »
C.ToolName = "Shockwave Hammer"
C.SerialFormat = "#%d"
C.ToolTip = "Click to bounce!"
C.Icon = ""                          -- ID de l'icône du marteau (vide = le nom s'affiche)

-- 🥇 Les N premiers numéros reçoivent le marteau DORÉ (même marteau, matières + effets en or)
C.GoldCount = 150

-- 📏 Taille du marteau (1 = taille de l'installeur : +20 % et manche long). Les animations suivent.
--    ⚠️ change-la AVANT de lancer l'installeur (il fabrique les outils à cette taille).
C.Scale = 1

-- ════════════════════════════════════════════════════════════════
-- 💥 REBOND (vérifié par le serveur : recharge, marteau en main, joueur vivant ; « au sol » vérifié par le client)
-- ════════════════════════════════════════════════════════════════
--  Force : "Petit", "Moyen" ou "Grand" (ou ajoute ton propre réglage dans Powers)
C.Power = "Moyen"
C.Powers = {
	-- [Noel178] beaucoup plus d'élan vers l'avant (la vitesse totale reste sous MaxSpeed : l'élan grandit pendant la montée)
	Petit = { Height = 14, Forward = 50 },     -- hauteur du saut (studs) et élan vers l'avant (studs/s)
	Moyen = { Height = 24, Forward = 74 },
	Grand = { Height = 36, Forward = 88 },
}
C.Bounce = {
	Cooldown = 3.0,                -- secondes entre deux rebonds
	AirBounce = true,              -- [Noel178] rebond aussi en l'air (1 fois avant de retoucher le sol) : salto + onde de choc en plein vol
	MaxSpeed = 112,                -- vitesse totale max (reste sous 120 : au-delà, le pass y voit un téléport)
	ForwardTime = 0.55,            -- [Noel178] durée de l'élan plein vers l'avant (ensuite il ralentit doucement jusqu'à l'atterrissage)
	AirSteer = 110,                -- [Noel178] contrôle en l'air pendant le rebond : degrés par seconde pour tourner vers où tu vas (0 = aucun)
	AirSteerDeadZone = 10,         -- [Noel178] en dessous de cet écart (degrés), on garde la direction : pas de dérive à gauche / à droite
	AimSnap = 14,                  -- [Noel178] si tu vises presque devant la caméra (écart en degrés), le rebond part PILE devant
	AirHop = 4,                    -- [Noel178] rebond lancé en l'air : petite remontée (studs) pour faire le salto avant l'onde de choc
	SlamDelay = 0.80,              -- [Noel178] on retombe les pieds SUR la masse à la fin du salto arrière (repère « Slam ») : onde de choc + rebond
	HopHeight = 7.5,               -- [Noel178] le saut du salto arrière (studs) : assez haut pour faire le salto et retomber sur la masse vers 0,8 s (0 = pas de saut)
	HopAt = 0.20,                  -- [Noel178] le saut part juste après la pirouette, quand la jambe est lancée en l'air (repère « Hop »)
	Keys = { Enum.KeyCode.Q, Enum.KeyCode.ButtonX },   -- en plus du clic / tap / gâchette (outil activé)
	MobileButton = true,           -- bouton « BOUNCE » à l'écran sur mobile
	FovKick = 10,                  -- [Noel178] coup de FOV à l'impact (0 = rien) : plus fort, rebond violent
	Shake = 0.6,                   -- [Noel178] secousse caméra à l'impact (0 = rien) : plus forte, rebond violent
	-- 🛡️ rebond refusé si le joueur a un de ces attributs à true (ex. { "InPVP", "InArena" })
	BlockedAttributes = {},
	-- 🛡️ fenêtre pendant laquelle ton anti-cheat doit ignorer la vitesse (attribut joueur « HammerBounceUntil »)
	AntiCheatGrace = 2.2,          -- [Noel178] un peu plus long : l’impact peut attendre l’atterrissage (saut de plus haut)
}

-- ════════════════════════════════════════════════════════════════
-- 🎬 ANIMATIONS (vides = en Studio on utilise les KeyframeSequences de l'installeur)
--    ReplicatedStorage ▸ NpcAnimations ▸ ShockwaveHammer : clic droit ▸ Save to Roblox, colle les IDs ici
-- ════════════════════════════════════════════════════════════════
C.Animations = {
	Idle = "",          -- Hammer_Idle    (garde à deux mains, boucle)
	Run = "",           -- Hammer_Run     (course, le marteau traîne à droite, boucle)
	Air = "",           -- Hammer_Air     (en l'air, boucle)
	Equip = "",         -- Hammer_Equip   (sortie du marteau)
	Bounce = "",        -- Hammer_Bounce  (pirouette + salto arrière + pieds sur la masse + rebond)
}
C.RunSpeedRef = 16      -- vitesse (studs/s) pour laquelle l'animation de course est faite

-- ════════════════════════════════════════════════════════════════
-- 🔊 SONS : un réglage par mouvement qui fait du bruit. Colle l'ID de ton son dans Id (ex. "rbxassetid://123" ou 123).
--    Id vide = son intégré de Roblox s'il y en a un (Equip, Swing, Slam, Ready), sinon silence.
--    [v178] déjà remplis avec des sons qui sont DÉJÀ dans ton jeu (nom du son entre parenthèses) ; change-les si tu veux.
--    Les sons des animations partent pile au bon moment (repères posés dans les animations du marteau).
-- ════════════════════════════════════════════════════════════════
C.Sounds = {
	-- 🧍 SORTIE DU MARTEAU (animation Equip)
	Equip      = { Id = "", Volume = 0.55 },   -- le marteau sort du dos (début)
	EquipSwing = { Id = "132696939822714", Volume = 0.4 },  -- le marteau passe par-dessus l'épaule (WeaponSounds ▸ cloth swish swing m1 miss sfx)
	EquipThud  = { Id = "131554175554758", Volume = 0.35 }, -- la masse se pose lourdement au sol (SoundService ▸ ImpactSound)

	-- 🏃 COURSE (animation Run)
	Footstep   = { Id = "", Volume = 0.25 },   -- chaque pas (2 par cycle)
	DragLoop   = { Id = "", Volume = 0.3 },    -- la masse qui racle le sol (son en BOUCLE, joué tant que tu cours)

	-- 🪂 ATTERRISSAGE (marteau en main, après un saut ou un rebond)
	Land       = { Id = "131554175554758", Volume = 0.3 },  -- (SoundService ▸ ImpactSound, plus doux)

	-- 💥 REBOND (animation Bounce, dans l'ordre)
	Swing      = { Id = "127747416982963", Volume = 0.5 },  -- 1) la pirouette : le marteau balaie autour de nous (WeaponSounds ▸ combat_melee_whoosh2)
	Kick       = { Id = "117660523052559", Volume = 0.4 },  -- 2) la jambe lancée en l'air (WeaponSounds ▸ sfx_whoosh_cloth_sh02)
	Flip       = { Id = "83073494381864", Volume = 0.45 },  -- 3) le salto arrière, gros souffle (WeaponSounds ▸ Twirl ▸ Whoosh SFX)
	Slam       = { Id = "131554175554758", Volume = 0.8 },  -- 4) les pieds SUR la masse : onde de choc + rebond (SoundService ▸ ImpactSound)
	Whoosh     = { Id = "9120709195", Volume = 0.4 },       -- 5) les pieds quittent la masse (WeaponSounds ▸ Whoosh Fast Short Dull)
	Catch      = { Id = "", Volume = 0.35 },   -- 6) les mains se resserrent sur le manche à la fin

	-- ⏱️ divers
	Ready      = { Id = "131794614393147", Volume = 0.2 },  -- rebond rechargé (le même que Scythe_Ready de la faux)
}
-- repère de l'animation → nom du son ci-dessus (tu peux changer le son utilisé pour un repère)
C.MarkerSounds = {
	Equip = { EquipSwing = "EquipSwing", EquipThud = "EquipThud" },
	Run = { Footstep = "Footstep" },
	Bounce = { Flip = "Flip", Kick = "Kick", Whoosh = "Whoosh", Catch = "Catch" },
}
C.SoundsForOthers = true          -- les autres joueurs entendent l'impact de ton rebond (plus doux)

-- ════════════════════════════════════════════════════════════════
-- ✨ TEXTURES VFX : [v178] déjà remplies avec des textures qui sont DÉJÀ dans ton jeu.
--    Vide = on reprend celle de la faux (SCYTHE_CONFIG ▸ Textures) ou une texture intégrée de Roblox.
-- ════════════════════════════════════════════════════════════════
C.Textures = {
	-- celles de la faux (SCYTHE_CONFIG ▸ Textures)
	Glow = "133344173218238", Spark = "115283803090853", Star = "134243357474323", Ring = "95228155227769",
	Smoke4x4 = "97241076326271",                    -- planche 4×4
	Slash = "132382955911561", Shard = "138762658253782",
	Snow = "",                                     -- flocon (vide = étoile de la faux)
	-- celles de l'effet de don (Workspace ▸ DonationEffect) : impact et rechargement du marteau
	Crescent = "12156357555",                      -- CrescentShockwave (croissants de souffle, planche 8×8)
	SurfaceWave = "11817596219",                   -- SurfaceShockwave (onde texturée au sol, planche 4×4)
	ScatterWave = "4936211373",                    -- ScatteredShockwave (onde éclatée)
	Streak = "7245988767",                         -- Sparks (traits d'étincelles)
	Rays = "1084961641",                           -- ThinRays (rayons de lumière)
	Sparkle = "11676151428",                       -- Sparkles (scintillement, planche 8×8)
	SoftRing = "8120269816",                       -- SoftRing (halo doux)
}

-- 🎨 couleurs (Normal = Noël rouge + or + vert, un peu de neige ; Gold = or comme la faux dorée)
C.Colors = {
	Normal = {
		Red = Color3.fromRGB(235, 45, 55),
		Gold = Color3.fromRGB(255, 205, 90),
		Green = Color3.fromRGB(60, 210, 110),
		Snow = Color3.fromRGB(240, 248, 255),
		Core = Color3.fromRGB(255, 246, 230),
		Number = Color3.fromRGB(255, 246, 230),
		NumberGlow = Color3.fromRGB(235, 45, 55),
	},
	Gold = {
		Red = Color3.fromRGB(255, 180, 60),
		Gold = Color3.fromRGB(255, 215, 110),
		Green = Color3.fromRGB(255, 240, 170),
		Snow = Color3.fromRGB(255, 250, 225),
		Core = Color3.fromRGB(255, 252, 235),
		Number = Color3.fromRGB(255, 248, 225),
		NumberGlow = Color3.fromRGB(255, 180, 60),
	},
}

-- ✨ Effets — true / false
C.Effects = {
	HeadTrails = true,            -- petites traînées sur la masse (comme la faux) pendant le tour et le slam
	GroundSplash = true,          -- grosse éclaboussure au sol au rebond (onde + éclats + neige)
	SnowFlakes = true,            -- un peu de neige dans l'éclaboussure (marteau normal)
	GoldStars = true,             -- étoiles qui scintillent sur le marteau doré
	NormalGlints = true,          -- [Noel178] éclats dorés qui scintillent aussi sur l'or du marteau normal
	GoldGlintRate = 3,            -- [Noel178] éclats par seconde sur chaque point de la masse (doré, 5 points)
	NormalGlintRate = 1.2,        -- [Noel178] pareil pour le marteau normal (moins, l'or n'y est qu'en bordures)
	MedalSwing = true,            -- médaillon numéroté en vrai pendule (comme la faux)
	MedalSwingSpeed = 0.8,
	MedalFriction = 0.09,
	MedalScale = 1.4,             -- taille du médaillon par rapport à celui de la faux
	-- [Noel178] nouveaux effets
	TrailLifetime = 0.5,          -- durée des traînées de la masse (secondes) : plus longues et plus larges
	TrailWidth = 1.35,            -- largeur des traînées (1 = la masse)
	SpeedLines = true,            -- lignes de vitesse discrètes (bras, jambes, autour du corps) pendant le salto et le vol
	WalkSparks = true,            -- petites étincelles de temps en temps quand la masse racle le sol en marchant
	ReadyFlash = true,            -- éclat sur la masse quand le rebond est rechargé
	GoldTrail = true,             -- marteau doré : traînée d'étincelles dorées quand il bouge
	GoldSparkle = 1.6,            -- marteau doré : multiplicateur des éclats qui scintillent (plus = plus d'éclats)
}
C.Glow = { Head = 2, NumberBrightness = 2.2 }

-- 📱 Appareils modestes : moins de particules
--   [Noel178] baisse AUTOMATIQUE quand les images par seconde tombent sous MinFPS (ou graphismes bas / particules coupées
--   dans les Settings du joueur, ou mobile) : moins d'effets, pas d'effets lointains, lignes de vitesse coupées
C.LowEnd = { ParticleScale = 0.5, MinFPS = 40, VeryLowFPS = 25 }
C.OthersFXDistance = 120          -- studs : effets des autres joueurs visibles en dessous

-- 🧪 Studio : chaque Play repart de zéro (compteur de numéros séparé, le vrai DataStore n'est jamais touché)
C.StudioFreshStart = true
C.Debug = true

return C
