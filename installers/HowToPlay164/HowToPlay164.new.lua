-- 📘 [HowToPlay164] How to Play : apparence d'origine + texte corrigé + boutons 3D + vue figée + 2 panneaux pub
--
--  164 (retours joueurs : panneaux lents / qui disparaissent / absents, caméra qui « téléporte » sans zoom) :
--    • 🛡️ vérification Roblox « pubs autorisées pour ce joueur » remise (elle était passée en commentaire par
--      erreur dans la 162 : panneau noir chez les joueurs qui ne peuvent pas voir de pub).
--    • 🔁 la fenêtre qui « clignote » au join (cachée une fraction de seconde par un autre menu) ne ferme plus
--      tout : 0,35 s de tolérance. Avant : l'intro était « consommée » → plus de recul ni de panneaux ensuite.
--      L'intro n'est terminée que par une VRAIE fermeture (Play, X, Tutorial…).
--    • 🎬 plus de caméra qui saute : le filet de sécurité ramène la caméra en douceur (vol de 1,1 s) au lieu
--      de la couper net ; un retour de l'intro après une coupure glisse en arrière (0,6 s) au lieu de sauter.
--    • 📺 panneaux plus fiables : nouvel essai de placement 0,35 s et 1 s après l'ouverture (taille finale de
--      la fenêtre, modèle arrivé en streaming…) ; un panneau visible n'est rangé qu'après 2 échecs de suite
--      (avant : 1 seul calcul raté pendant une animation le faisait disparaître presque tout de suite).
--    • ↔️ plus d'espace avec le bord de l'écran : marge 10 % (avant 6 %), zone de sécurité du téléphone
--      (encoche, coins arrondis) respectée, et la taille tient compte de l'inclinaison du panneau (son bord
--      extérieur, plus proche, dépassait un peu de l'écran).
--    • 🚪 panneaux impossibles à poser (pas autorisé, AFK, pas de place…) → ouverture NORMALE : pas de recul,
--      pas de zoom (avant : caméra reculée sans panneau, puis zoom).
--
--  162 (après les tests de la 161) :
--    • 🧱 vue restreinte (pas de place derrière le joueur) : les panneaux n'apparaissaient pas, car un mur était
--      entre la caméra et leur place → refusés. Maintenant, comme l'option « Invisicam » de Roblox : les
--      quelques pièces qui CACHENT un panneau deviennent invisibles POUR CE JOUEUR SEULEMENT
--      (LocalTransparencyModifier, rien n'est changé sur le serveur ni pour les autres, collisions intactes)
--      tant que le panneau est là ; elles réapparaissent dès qu'il est rangé. Un SOL n'est jamais caché.
--      Seuls le terrain (impossible à cacher), un sol devant le centre du panneau ou plus de 40 pièces
--      empêchent encore un panneau.
--
--  161 (après les tests de la 160) :
--    • 📺 panneaux qui n'apparaissaient pas au début : le jeu est en StreamingEnabled, le modèle des panneaux
--      arrive un peu APRÈS l'ouverture du How to Play → avant, plus rien ne les replaçait. Maintenant son
--      arrivée relance le placement. Les pièces invisibles (murs invisibles…) ne bloquent plus un panneau ;
--      s'il est caché à sa taille idéale, il est essayé un peu plus grand (donc plus près de la caméra).
--    • 🧱 pas de place derrière : la caméra essaie un peu plus haut (22° → 30° → 38° vers le bas, limite 38° :
--      toujours en diagonale, jamais vue du dessus), même axe. Vraiment pas de place → comportement d'avant.
--    • 🌫️ flou de profondeur aussi avec la caméra reculée, encore plus proche (0,8 stud net autour des panneaux).
--    • 🎬 zoom : 1,1 s (entre 0,85 et 1,4), même courbe douce.
--    • essais pour figer la vue : 40 essais rapides (12 s) puis 1 essai / 1,5 s tant que la fenêtre est ouverte.
--
--  160 (après les tests de la 159) :
--    • pas de place derrière le joueur → on ne cherche PAS un autre angle : même comportement qu'avant
--      (caméra normale figée, panneaux qui suivent la fenêtre et glissent sur les côtés à la fermeture) ;
--    • 🛡️ caméra FIABLE : la caméra n'est plus jamais passée en « Scriptable ». Elle reste « Custom » (celle de
--      Roblox) et ce script pose seulement la vue par-dessus, image par image, tant que la fenêtre est ouverte.
--      À la fermeture il arrête : rien à « rendre », donc rien ne peut rester figé (avant : si un autre script
--      bougeait la caméra pendant l'ouverture, elle pouvait rester figée jusqu'à quitter le jeu) ;
--    • 🛡️ filet à chaque image : fenêtre plus vraiment à l'écran (cachée, détruite, déplacée…) → fermeture
--      tout de suite : vue, déplacements et souris rendus ; plus d'essais sans fin pour figer la vue.
--
--  159 (vidéo de référence analysée image par image) :
--    • 🎬 OUVERTURE AU JOIN (1re fois de la partie, seulement) : la caméra est RECULÉE derrière le joueur (plus
--      haut, plus loin), les 2 panneaux pub sont POSÉS DANS LE DÉCOR juste devant elle (même place à l'écran
--      qu'avant). Ils ne bougent plus avec la fenêtre : on croit qu'ils font partie du décor.
--    • 🎬 FERMETURE de ce How to Play du join (Play, X, Tutorial…) : la fenêtre part vite (0,14 s), puis après
--      0,1 s la caméra AVANCE jusqu'à la caméra normale (0,85 s, rapide puis douce). Les panneaux restent à
--      leur place dans le monde : la caméra passe entre eux, ils sortent de l'écran par les côtés. Le joueur
--      peut bouger tout de suite (la caméra normale est rendue dès la fermeture, le zoom s'y fond).
--    • 🧱 endroit fermé : la place de la caméra reculée est testée (sphère de 1,5 stud, vers l'arrière puis
--      d'autres angles, puis plus haut). Pas assez de place → pas de recul (panneaux comme en 156).
--    • 🔁 ouvertures suivantes (bouton du haut) : fenêtre normale, SANS recul et SANS panneaux pub.
--    • zoom FOV de UIFocus coupé pour ce menu (la référence n'en a pas : seule la caméra avance).
--
--  156 (après les tests de la 155) :
--    • SORTIE refaite : la VRAIE fenêtre rapetisse doucement jusqu'à disparaître (0,24 s), sans copie
--      (avant : une copie descendait, ses éléments se déformaient puis elle disparaissait d'un coup) ;
--      les panneaux pub glissent hors de l'écran vers leur côté (gauche → à gauche, droite → à droite) ;
--    • panneaux un peu tournés, comme sur l'image de référence : le bord extérieur un peu plus proche,
--      le côté intérieur un tout petit peu plus haut ;
--    • les panneaux restent tant que la fenêtre est ouverte : ils partent SEULEMENT si le joueur est AFK
--      (2 min sans vraie action = même règle que le compteur, ou arrivé par reload AFK sans rien toucher).
--      Plus rangés quand on change de fenêtre sur PC, plus rangés après 60 s.
--    • l'ouverture ne change pas (la fenêtre monte un peu avec un petit rebond, les panneaux suivent).
--
--  Ce script ne modifie pas les autres scripts du How to Play (seul « animations » est retouché par
--  l'installeur : plus de chute avec rebond, c'est ce script qui anime toute la fenêtre).
--  Couper les pubs : ADS.Enabled = false ci-dessous, ou en direct : workspace:SetAttribute("HowToPlayAds", false).

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local GuiService = game:GetService("GuiService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local ADS = {
	Enabled = true,
	Model = "HowToPlayAds164",
	IdleLimit = 120,         -- s sans vraie action = AFK (même règle que le compteur PlayerCount154)
	-- Roblox dit pour CHAQUE joueur s'il peut voir des pubs (PolicyService : par ex. certains pays, ou un
	-- compte d'enfant). Ces joueurs ne reçoivent de toute façon aucune pub : le panneau resterait noir.
	-- La doc Roblox demande de ne pas leur montrer d'emplacement pub. false = ne plus vérifier.
	RespectPolicy = true,
	Tilt = 8,                -- degrés : bord EXTÉRIEUR du panneau un peu plus proche (comme la référence)
	Roll = 1.5,              -- degrés : côté INTÉRIEUR un tout petit peu plus haut (comme la référence)
	Margin = 0.10,           -- [HowToPlay164] marge de chaque côté = 10 % de l'espace libre (avant 6 %)…
	MarginMinY = 0.05,       -- …et au moins 5 % de la hauteur d'écran (avant 3 %)
	TiltShrink = 0.92,       -- [HowToPlay164] panneau incliné : son bord extérieur paraît plus grand → 8 % plus petit
	RetryAt = { 0.35, 1.0 }, -- [HowToPlay164] nouveaux essais de placement après l'ouverture (s)
	MaxHeight = 0.62,        -- au plus 62 % de la hauteur d'écran
	MinWidthPx = 110,        -- plus petit à l'écran → pas de panneau de ce côté
	MinScreenShare = 0.03,   -- au moins 3 % de l'écran (Roblox : 1,5 % pour compter une vue)
	MinDepth = 5, MaxDepth = 70,   -- panneaux 8,4 studs : près de la caméra (moins de risque d'être cachés)
	MoveTime = 0.35,               -- s : rescale doux quand l'écran change
}
local VIEW = {
	Yaw = 1.6, Pitch = 1.0, Speed = 4,  -- mouvement de la vue avec la souris (PC), en degrés : comme Santa
	Blur = 18,                           -- même flou que UIFocus quand il n'y a pas de panneaux
	DepthBlur = 1,                       -- flou de profondeur quand les panneaux sont là ([HowToPlay162] plus fort)
	FocusRadius = 0.8,                   -- [HowToPlay162] studs nets autour des panneaux (panneau tourné : ±0,6)
	FadeTime = 0.3,
	-- 🛡️ garde GPU : flou de profondeur coupé si, avec lui, l'image dure en moyenne plus de 1/48 s
	SlowFrame = 1 / 48,
	-- 🎬 ouverture = monte de 6 % de l'écran en 0,3 s (petit rebond), les panneaux suivent ;
	--    sortie = la fenêtre rapetisse jusqu'à rien (0,24 s), les panneaux glissent hors de l'écran (0,32 s)
	Slide = 0.06, OpenTime = 0.3, ExitTime = 0.24, BoardExitTime = 0.32,
	ZoomOffset = 0,                      -- zoom de UIFocus (FOVOffset = 0 pour ce menu depuis la 162)
	-- [HowToPlay162] 🎬 caméra du join (comme la référence)
	IntroWindow = 180,                   -- s après l'arrivée : seule la 1re ouverture dans ce délai a le recul
	IntroDist = 38,                      -- studs : recul voulu (caméra → tête du joueur)
	IntroPitch = 22,                     -- degrés : regarde un peu plus vers le bas
	IntroPitches = { 22, 30, 38 },       -- [HowToPlay162] pas de place → un peu plus haut (limite 38° : diagonale)
	IntroMinExtra = 20,                  -- studs de recul en plus du zoom normal, au minimum (place des panneaux)
	IntroRadius = 1.5,                   -- sphère testée sur le chemin de la caméra (endroit fermé)
	IntroSwayYaw = 0.8, IntroSwayPitch = 0.5,   -- petit mouvement de souris (panneaux = décor)
	IntroExitTime = 0.14,                -- s : la fenêtre part vite (comme la référence)
	FlyDelay = 0.1, FlyTime = 1.1,       -- s : petite pause puis la caméra avance ([HowToPlay162] courbe douce, voir startFly)
}
local CLICK_SOUND_ID = "rbxassetid://8816939097"
local GOLD = "rgb(255, 215, 0)"
local function g(s) return '<font color="' .. GOLD .. '">' .. s .. "</font>" end

-- ═══════════════════════════════ 1) CARTE « EARN POINTS » ═══════════════════════════════
local CARD1 = {
	"• Earn " .. g("1 point") .. " every second",
	"• You can stay " .. g("AFK"),
	"• " .. g("+100 pts") .. " per checkpoint & kill",
	"• Quests & daily rewards",
	"• " .. g("Rebirth") .. " to earn points again",
}
local function plain(t) return (tostring(t):gsub("<[^<>]->", "")) end

local function fitsAt(text, size, box)
	local ok, b = pcall(function()
		return TextService:GetTextSize(text, size, Enum.Font.FredokaOne, Vector2.new(10000, 10000))
	end)
	return ok and b.X <= box.X * 0.97 and b.Y <= box.Y * 1.02
end
-- une SEULE taille pour les 5 lignes : la plus grande qui rentre pour toutes
local function fitCommon(labels)
	local best = 8
	local lo, hi = 8, 80
	while lo <= hi do
		local mid = math.floor((lo + hi) / 2)
		local ok = true
		for _, l in ipairs(labels) do
			if not fitsAt(plain(l.Text), mid, l.AbsoluteSize) then ok = false break end
		end
		if ok then best, lo = mid, mid + 1 else hi = mid - 1 end
	end
	for _, l in ipairs(labels) do l.TextSize = best end
end

local function fixCard1(card)
	local lines = {}
	for _, c in ipairs(card:GetChildren()) do
		if c:IsA("TextLabel") and string.sub(plain(c.Text):gsub("^%s+", ""), 1, 3) == "•" then
			table.insert(lines, c)
		end
	end
	if #lines ~= #CARD1 then return end -- pas la carte attendue : on n'y touche pas
	table.sort(lines, function(a, b) return a.Position.Y.Scale < b.Position.Y.Scale end)
	for i, l in ipairs(lines) do
		l.RichText = true
		l.Text = CARD1[i]
		l.TextScaled = false
		l.TextWrapped = false
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextYAlignment = Enum.TextYAlignment.Center
		l.AnchorPoint = Vector2.zero
		l.Position = UDim2.fromScale(0.205, 0.225 + (i - 1) * 0.152)
		l.Size = UDim2.fromScale(0.77, 0.15)
	end
	local pending = false
	local function refit()
		if pending then return end
		pending = true
		task.defer(function() pending = false; fitCommon(lines) end)
	end
	card:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit)
	refit()
end

-- ═══════════════════════ 2) BOUTONS 3D (style Settings, couleurs d'origine) ═══════════════════════
local clickSound
local function playClick()
	if not clickSound then
		clickSound = Instance.new("Sound")
		clickSound.Name = "HTP164_Click"
		clickSound.SoundId = CLICK_SOUND_ID
		clickSound.Volume = 0.5
		clickSound.Parent = SoundService
	end
	SoundService:PlayLocalSound(clickSound)
end

local function style3D(btn)
	if not (btn and btn:IsA("GuiButton")) or btn:FindFirstChild("HTP164_Face") then return end
	local depth = 5
	local corner = btn:FindFirstChildOfClass("UICorner")
	local grad = btn:FindFirstChildOfClass("UIGradient")
	local stroke = btn:FindFirstChildOfClass("UIStroke")
	local label = btn:FindFirstChildOfClass("TextLabel")
	local base = stroke and stroke.Color or Color3.fromRGB(16, 164, 0)
	local edgeColor = Color3.new(base.R * 0.62, base.G * 0.62, base.B * 0.62)

	-- socle (plus foncé, dessous) — [HowToPlay162] SANS contour
	local edge = Instance.new("Frame")
	edge.Name = "HTP164_Edge"
	edge.BackgroundColor3 = edgeColor
	edge.BorderSizePixel = 0
	edge.Position = UDim2.fromOffset(0, depth)
	edge.Size = UDim2.new(1, 0, 1, -depth)
	edge.ZIndex = btn.ZIndex
	edge.Active = false
	if corner then corner:Clone().Parent = edge end
	edge.Parent = btn

	-- dessus : la couleur, le dégradé et les coins D'ORIGINE du bouton (pas de contour : il cassait le relief)
	local face = Instance.new("Frame")
	face.Name = "HTP164_Face"
	face.BackgroundColor3 = btn.BackgroundColor3
	face.BackgroundTransparency = btn.BackgroundTransparency
	face.BorderSizePixel = 0
	face.Size = UDim2.new(1, 0, 1, -depth)
	face.ZIndex = btn.ZIndex + 1
	face.Active = false
	if corner then corner:Clone().Parent = face end
	face.Parent = btn
	-- dégradé et contour COPIÉS sur le dessus ; ceux d'origine restent sur le bouton (invisibles) pour
	-- que le script « hover effect » continue de marcher : son reflet est recopié sur le dessus
	if grad then
		local fg = grad:Clone(); fg.Parent = face
		grad:GetPropertyChangedSignal("Offset"):Connect(function() fg.Offset = grad.Offset end)
	end
	if stroke then stroke.Enabled = false end   -- [HowToPlay162] contour d'origine caché (remis à la désinstallation : c'est la copie du joueur)
	if label then
		label.Parent = face
		label.ZIndex = btn.ZIndex + 2
	end
	btn.BackgroundTransparency = 1
	btn.AutoButtonColor = false

	local function press(down) face.Position = UDim2.fromOffset(0, down and depth or 0) end
	btn.MouseButton1Down:Connect(function() press(true) end)
	btn.MouseButton1Up:Connect(function() press(false) end)
	btn.MouseLeave:Connect(function() press(false) end)
	btn.Activated:Connect(function()
		playClick()
		task.delay(0.08, function() press(false) end)
	end)
end


-- ═════════════ 3) OUVERTURE / FERMETURE (comme Settings et Streak) + VUE FIGÉE + PANNEAUX PUB ═════════════
local htp, inner, htpGui
local lastInput = nil          -- dernière VRAIE action (nil = aucune)
local adsAllowed = nil         -- PolicyService (nil = pas encore su)
local isOpen = false           -- la fenêtre est à l'écran (et la vue est figée)
-- [HowToPlay162] 🎬 1re ouverture de la partie (au join) = recul caméra + panneaux ; les suivantes : rien
local introDone, introOpen, scriptT0 = false, false, os.clock()

local EASE_BACK, EASE_QUAD = Enum.EasingStyle.Back, Enum.EasingStyle.Quad
local OUT, IN = Enum.EasingDirection.Out, Enum.EasingDirection.In
local CENTER = UDim2.new(0.5, 0, 0.5, 0)
local LOW = UDim2.new(0.5, 0, 0.5 + VIEW.Slide, 0)   -- départ / arrivée de l'animation (comme Settings)

local function tween(obj, t, props, style, dir)
	local tw = TweenService:Create(obj, TweenInfo.new(t, style or EASE_QUAD, dir or OUT), props)
	tw:Play()
	return tw
end
local function ease(a, style, dir)
	return TweenService:GetValue(math.clamp(a, 0, 1), style, dir)
end

-- 💤 statut du joueur
local function serverSaysAfk() return player:GetAttribute("IdleAFK") == true end
-- posé par le script serveur HowToPlayJoin162 : false = a lancé le jeu, true = arrivé par un téléport
local function joinKnown() return player:GetAttribute("JoinedByTeleport") ~= nil end
-- lancer le jeu = une vraie action, comptée au moment où il VOIT la fenêtre (pas au début du chargement) ;
-- un reload AFK / téléport : il faudra une vraie action. Une seule fois par partie.
local joinCredit = true
local function applyJoinKind()
	if joinCredit and isOpen and player:GetAttribute("JoinedByTeleport") == false then
		joinCredit = false
		lastInput = math.max(lastInput or 0, os.clock())
	end
end
local function playerActive()
	return lastInput ~= nil and (os.clock() - lastInput) < ADS.IdleLimit
end
local function adsOn()
	return ADS.Enabled and workspace:GetAttribute("HowToPlayAds") ~= false
end
local function loaderRevealed()
	return playerGui:GetAttribute("LoaderRevealed") == true or not playerGui:FindFirstChild("LoadingScreen")
end
-- la fenêtre est VRAIMENT à l'écran (pas sous l'écran noir du chargement)
local function shownNow()
	return htp ~= nil and htp.Parent ~= nil and htpGui ~= nil and htpGui.Enabled and htp.Visible
		and htp:IsDescendantOf(playerGui)   -- [HowToPlay162] fenêtre détruite / déplacée → plus à l'écran
		and inner ~= nil and inner.Visible and loaderRevealed()
end

local controls
local function getControls()
	if controls ~= nil then return controls or nil end
	controls = false
	local ps = player:FindFirstChild("PlayerScripts")
	local pm = ps and ps:FindFirstChild("PlayerModule")
	if pm then pcall(function() controls = require(pm):GetControls() end) end
	return controls or nil
end

local function boards()
	local m = workspace:FindFirstChild(ADS.Model)
	local l = m and m:FindFirstChild("AdBoardL")
	local r = m and m:FindFirstChild("AdBoardR")
	if l and r and l:IsA("BasePart") and r:IsA("BasePart") then return l, r end
	return nil
end

-- [HowToPlay164] petites aides regroupées dans UNE table (limite de 200 locaux)
local HTP = { suspendTok = 0, suspended = false, introShown = false, retryTok = 0 }
-- zone de sécurité de l'appareil, en pixels d'écran : Vector2(gauche, droite) ; nil = inconnue
function HTP.safeArea()
	if not HTP.safeGui or not HTP.safeGui.Parent then
		local ok = pcall(function()
			local g2 = Instance.new("ScreenGui")
			g2.Name = "HTP164_Safe"; g2.ResetOnSpawn = false; g2.IgnoreGuiInset = true; g2.Enabled = true
			g2.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
			local f = Instance.new("Frame"); f.Name = "Area"; f.BackgroundTransparency = 1
			f.Size = UDim2.fromScale(1, 1); f.Active = false; f.Parent = g2
			g2.Parent = playerGui
			HTP.safeGui = g2
		end)
		if not ok then return nil end
	end
	local f = HTP.safeGui:FindFirstChild("Area")
	if not f or f.AbsoluteSize.X < 50 then return nil end
	return Vector2.new(f.AbsolutePosition.X, f.AbsolutePosition.X + f.AbsoluteSize.X)
end
local scene = nil      -- { base, last, sx, sy, blur, dof, conns, t0 } : vue figée + effets
-- [board] = { rect = {x,y,w}, from, to, rt0, off = {from,to,t0,dur,style,dir,done}, rest, leaving }
-- Un panneau n'est déplacé QUE par placeAll(), appelé à chaque image SEULEMENT pendant que la fenêtre est
-- ouverte ou en train de se fermer : plus aucune animation qui continue toute seule après la fermeture.
local slots = {}
local parkCF = {}
local frameRef = nil   -- l'objet dont la position donne le mouvement (la fenêtre, ou sa copie qui se ferme)
local refLive = false  -- false : caméra figée de la scène ; true : caméra actuelle (pendant la fermeture)

-- [HowToPlay162] 🧱 pièces cachées POUR CE JOUEUR SEULEMENT pendant qu'un panneau est là (vue restreinte)
--   [panneau] = { [pièce] = LocalTransparencyModifier d'origine }
local hiddenBy = {}
local function unhide(b)
	local h = hiddenBy[b]
	if not h then return end
	hiddenBy[b] = nil
	for p, old in pairs(h) do
		local stillUsed = false
		for _, oh in pairs(hiddenBy) do if oh[p] ~= nil then stillUsed = true break end end
		if not stillUsed and p.Parent then p.LocalTransparencyModifier = old end
	end
end
local function hideFor(b, set)
	local prev = hiddenBy[b]
	if not set or not next(set) then unhide(b) return end
	local h = {}
	for p in pairs(set) do
		local old = prev and prev[p]
		if old == nil then
			for _, oh in pairs(hiddenBy) do if oh[p] ~= nil then old = oh[p] break end end
		end
		if old == nil then old = p.LocalTransparencyModifier end
		h[p] = old
		p.LocalTransparencyModifier = 1
	end
	hiddenBy[b] = h
	-- pièces de l'ancien masque qui ne servent plus → remises
	if prev then
		for p, old in pairs(prev) do
			if h[p] == nil then
				local stillUsed = false
				for ob, oh in pairs(hiddenBy) do if ob ~= b and oh[p] ~= nil then stillUsed = true break end end
				if not stillUsed and p.Parent then p.LocalTransparencyModifier = old end
			end
		end
	end
end

local function park(b)
	slots[b] = nil
	unhide(b)   -- [HowToPlay162] les pièces cachées pour ce panneau réapparaissent
	if parkCF[b] then b.CFrame = parkCF[b] end
end
local function parkAll()
	for b in pairs(slots) do park(b) end
	-- sécurité : un panneau resté hors de sa place de rangement est remis
	for _, b in ipairs({ boards() }) do
		if parkCF[b] and not slots[b] and b.CFrame ~= parkCF[b] then b.CFrame = parkCF[b] end
	end
end
local function visibleSlots()
	for _, sl in pairs(slots) do if not sl.leaving then return true end end
	return false
end

-- décalage vertical ACTUEL de la fenêtre (en pixels) par rapport à sa place finale (centre)
local function frameOffsetPx()
	local f = frameRef
	local p = f and f.Parent
	if not (p and p:IsA("GuiBase2d")) then return 0 end
	return (f.Position.Y.Scale - 0.5) * p.AbsoluteSize.Y + f.Position.Y.Offset
end
local function slidePx()
	local p = htp and htp.Parent
	return (p and p:IsA("GuiBase2d") and p.AbsoluteSize.Y or 600) * VIEW.Slide
end

-- FOV FINAL (après le zoom de UIFocus) : sert à choisir la place, pas à poser le panneau
local function finalFOV(cam)
	if scene and os.clock() - scene.t0 > 0.6 then return cam.FieldOfView end
	local n = cam:GetAttribute("UIFocusNormalFOV")
	if type(n) == "number" then return math.clamp(n + VIEW.ZoomOffset, 1, 120) end
	return cam.FieldOfView
end

-- ── pose les panneaux pour CETTE image : même mouvement que la fenêtre, taille fixe à l'écran ──
local function rectNow(sl, now)
	if not sl.to then return sl.rect end
	local a = math.clamp((now - sl.rt0) / ADS.MoveTime, 0, 1)
	local e = ease(a, EASE_QUAD, OUT)
	local f, t = sl.from, sl.to
	local r = { x = f.x + (t.x - f.x) * e, y = f.y + (t.y - f.y) * e, w = f.w + (t.w - f.w) * e }
	if a >= 1 then sl.rect, sl.to = t, nil end
	return r
end
local function placeAll()
	local cam = workspace.CurrentCamera
	if not cam or not next(slots) then return end
	local camCF = (refLive or not scene) and cam.CFrame or scene.base
	local vp = cam.ViewportSize
	if vp.X < 2 or vp.Y < 2 then return end
	local now = os.clock()
	-- [HowToPlay162] caméra reculée : panneaux POSÉS dans le décor (ne suivent ni la fenêtre ni le zoom)
	local pinned = scene ~= nil and scene.pulled and not refLive
	local fo = pinned and 0 or frameOffsetPx()
	local h = math.tan(math.rad(pinned and finalFOV(cam) or cam.FieldOfView) / 2)
	local pxToStud = 2 * h / vp.Y
	local look, up, right = camCF.LookVector, camCF.UpVector, camCF.RightVector
	local minDepth, finished = nil, nil
	for b, sl in pairs(slots) do
		local r = rectNow(sl, now)
		local off = sl.rest or 0
		local o = sl.off
		if o then
			local a = o.dur > 0 and math.clamp((now - o.t0) / o.dur, 0, 1) or 1
			off = o.from + (o.to - o.from) * ease(a, o.style, o.dir)
			if a >= 1 then
				sl.off, sl.rest = nil, o.to
				if o.done then finished = finished or {}; table.insert(finished, o.done) end
			end
		end
		local offX = 0
		local ox = sl.offX
		if ox then
			local a = ox.dur > 0 and math.clamp((now - ox.t0) / ox.dur, 0, 1) or 1
			offX = ox.from + (ox.to - ox.from) * ease(a, ox.style, ox.dir)
			if a >= 1 then
				sl.offX = nil
				if ox.done then finished = finished or {}; table.insert(finished, ox.done) end
			end
		end
		local x = ((r.x + offX) / vp.X) * 2 - 1
		local y = 1 - ((r.y + fo + off) / vp.Y) * 2
		local dir = (look + right * (x * h * vp.X / vp.Y) + up * (y * h)).Unit
		local depth = b.Size.X / (r.w * pxToStud)
		local pos = camCF.Position + dir * (depth / dir:Dot(look))
		-- face à l'écran, puis un peu tourné comme la référence : bord extérieur plus proche (Tilt),
		-- côté intérieur un peu plus haut (Roll). side = -1 à gauche, +1 à droite.
		local sd = sl.side or 1
		b.CFrame = CFrame.lookAt(pos, pos - look, up)
			* CFrame.Angles(0, math.rad(-sd * ADS.Tilt), 0) * CFrame.Angles(0, 0, math.rad(sd * ADS.Roll))
		if not sl.leaving then minDepth = minDepth and math.min(minDepth, depth) or depth end
	end
	if scene and minDepth then scene.dof.FocusDistance = minDepth end
	if finished then for _, fn in ipairs(finished) do fn() end end
end

-- ── où mettre chaque panneau : centré dans l'espace libre de chaque côté, avec des marges ──
local function computeRects()
	local cam = workspace.CurrentCamera
	if not (cam and htp and htp.Parent) then return {} end
	local l, r = boards()
	if not l then return {} end
	local vp = cam.ViewportSize
	-- place FINALE de la fenêtre (centrée), calculée depuis son parent : juste après un changement de
	-- Position, AbsolutePosition n'est pas encore à jour (il l'est à l'image suivante)
	local pg = htp.Parent
	if not (pg and pg:IsA("GuiBase2d")) then return {} end
	local tl = GuiService:GetGuiInset()                                       -- barre du haut / encoche
	local size, ap, pos = htp.AbsoluteSize, htp.AnchorPoint, htp.Position
	local left = tl.X + pg.AbsolutePosition.X + pos.X.Scale * pg.AbsoluteSize.X + pos.X.Offset - ap.X * size.X
	local right = left + size.X
	local midY = tl.Y + pg.AbsolutePosition.Y + 0.5 * pg.AbsoluteSize.Y + (0.5 - ap.Y) * size.Y
	local camCF = scene and scene.base or cam.CFrame
	local fov = finalFOV(cam)
	local h = math.tan(math.rad(fov) / 2)
	local pxToStud = 2 * h / vp.Y
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = { player.Character }
	local adsModel = workspace:FindFirstChild(ADS.Model)
	if adsModel then table.insert(ignore, adsModel) end
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	-- [HowToPlay162] une pièce INVISIBLE (mur invisible, zone…) ne cache pas la pub : ignorée
	local function blocked(origin, vec)
		for _ = 1, 5 do
			local hit = workspace:Raycast(origin, vec, params)
			if not hit then return false end
			local p = hit.Instance
			if p:IsA("BasePart") and not p:IsA("Terrain") and p.Transparency >= 0.9 then
				table.insert(ignore, p)
				params.FilterDescendantsInstances = ignore
			else
				return true
			end
		end
		return true
	end
	-- [HowToPlay162] liste des pièces VISIBLES entre la caméra et le panneau (nil = terrain / trop de pièces)
	local function blockersOn(origin, vec, found, isCenter)
		local ig = table.clone(ignore)
		local p2 = RaycastParams.new()
		p2.FilterType = Enum.RaycastFilterType.Exclude
		p2.FilterDescendantsInstances = ig
		p2.RespectCanCollide = false   -- un décor sans collision cache aussi la pub à l'écran
		for _ = 1, 12 do
			local hit = workspace:Raycast(origin, vec, p2)
			if not hit then return true end
			local p = hit.Instance
			if not p:IsA("BasePart") or p:IsA("Terrain") then return false end
			-- un SOL (touché par le dessus) n'est jamais caché : sinon tout le sol disparaîtrait. Il ne gêne
			-- que s'il cache le CENTRE du panneau ; sur un bord, le panneau reste (presque entier) visible.
			if hit.Normal.Y > 0.7 and p.Transparency < 0.9 then return not isCenter end
			if p.Transparency < 0.9 then found[p] = true end
			table.insert(ig, p)
			p2.FilterDescendantsInstances = ig
		end
		return false
	end
	local function ray(px, py)
		local x = (px / vp.X) * 2 - 1
		local y = 1 - (py / vp.Y) * 2
		return (camCF.LookVector + camCF.RightVector * (x * h * vp.X / vp.Y) + camCF.UpVector * (y * h)).Unit
	end
	local out = {}
	-- [HowToPlay164] zone de sécurité de l'appareil (encoche, coins arrondis) : les panneaux restent dedans
	local sL, sR = 0, vp.X
	local safe = HTP.safeArea()
	if safe then sL, sR = math.max(0, safe.X), math.min(vp.X, safe.Y) end
	for i, gap in ipairs({ { sL, left }, { right, sR } }) do
		local b = (i == 1) and l or r
		local gw = gap[2] - gap[1]
		local margin = math.max(gw * ADS.Margin, vp.Y * ADS.MarginMinY)
		local wIdeal = math.min(gw - 2 * margin, vp.Y * ADS.MaxHeight * (b.Size.X / b.Size.Y)) * ADS.TiltShrink
		-- [HowToPlay162] taille idéale, puis un peu plus grand (= plus près de la caméra) si quelque chose le cache
		local wBig = math.min((gw - 2 * margin) * ADS.TiltShrink, wIdeal * 1.25, vp.Y * 0.75 * (b.Size.X / b.Size.Y))   -- [HowToPlay164] même marge
		for _, wPx in ipairs(wBig > wIdeal + 4 and { wIdeal, wBig } or { wIdeal }) do
		if out[b] then break end
		local hPx = wPx * b.Size.Y / b.Size.X
		if wPx >= ADS.MinWidthPx and (wPx * hPx) / (vp.X * vp.Y) >= ADS.MinScreenShare then
			local depth = b.Size.X / (wPx * pxToStud)
			-- [HowToPlay162] caméra reculée : le panneau doit être DEVANT la caméra normale (elle passe entre eux)
			if depth >= ADS.MinDepth and depth <= ADS.MaxDepth and not (scene and scene.maxDepth and depth > scene.maxDepth) then
				local cx = (gap[1] + gap[2]) / 2
				-- rien ne doit cacher la pub : centre + 4 coins vérifiés jusqu'au panneau
				local free = true
				for _, pt in ipairs({ { 0, 0 }, { -0.45, -0.45 }, { 0.45, -0.45 }, { -0.45, 0.45 }, { 0.45, 0.45 } }) do
					local d = ray(cx + pt[1] * wPx, midY + pt[2] * hPx)
					if blocked(camCF.Position, d * (depth / d:Dot(camCF.LookVector) + 0.5)) then
						free = false
						break
					end
				end
				if free then out[b] = { x = cx, y = midY, w = wPx } end
			end
		end
		end   -- [HowToPlay162] fin des tailles essayées
		-- [HowToPlay162] 🧱 toujours caché (vue restreinte) → taille idéale, et les pièces qui le cachent seront
		--   invisibles pour ce joueur seulement (9 points vérifiés sur le panneau)
		if not out[b] and wIdeal >= ADS.MinWidthPx then
			local wPx = wIdeal
			local hPx = wPx * b.Size.Y / b.Size.X
			local depth = b.Size.X / (wPx * pxToStud)
			if (wPx * hPx) / (vp.X * vp.Y) >= ADS.MinScreenShare and depth >= ADS.MinDepth and depth <= ADS.MaxDepth
				and not (scene and scene.maxDepth and depth > scene.maxDepth) then
				local cx = (gap[1] + gap[2]) / 2
				local found, ok = {}, true
				for _, px in ipairs({ -0.5, 0, 0.5 }) do
					for _, py in ipairs({ -0.5, 0, 0.5 }) do
						local d = ray(cx + px * wPx, midY + py * hPx)
						if not blockersOn(camCF.Position, d * (depth / d:Dot(camCF.LookVector) + 0.6), found, px == 0 and py == 0) then ok = false end
					end
				end
				local count = 0
				for _ in pairs(found) do count += 1 end
				if ok and count <= 40 then out[b] = { x = cx, y = midY, w = wPx, hide = found } end
			end
		end
	end
	return out
end

-- ── flou : normal (comme UIFocus) sans panneaux ; flou de PROFONDEUR (panneaux nets) avec ──
-- GPU : un effet éteint (Enabled = false) ne coûte rien → UN SEUL allumé à la fois (les deux : 0,3 s de fondu)
local fxLow = false     -- appareil trop juste : plus de flou de profondeur jusqu'à la fin de la session
local function fade(fx, prop, value)
	if not fx or not fx.Parent then return end
	local tok = (fx:GetAttribute("HTP164Tok") or 0) + 1
	fx:SetAttribute("HTP164Tok", tok)
	if value > 0 then fx.Enabled = true end
	tween(fx, VIEW.FadeTime, { [prop] = value }).Completed:Connect(function()
		if value <= 0 and fx.Parent and fx:GetAttribute("HTP164Tok") == tok then fx.Enabled = false end
	end)
end
local function updateBlur()
	local s = scene
	if not s then return end
	local withBoards = visibleSlots()
	local depth = withBoards and not fxLow
	-- [HowToPlay162] caméra reculée : flou de profondeur aussi (demande de l'utilisateur), panneaux nets
	if s.mode == (withBoards and (depth and "dof" or "none") or "blur") then return end
	s.mode = withBoards and (depth and "dof" or "none") or "blur"
	fade(s.blur, "Size", withBoards and 0 or VIEW.Blur)
	fade(s.dof, "FarIntensity", depth and VIEW.DepthBlur or 0)
	-- 🛡️ garde GPU : 1,5 s mesurées avec le flou de profondeur ; image plus longue que 1/48 s → coupé
	if depth and not s.gpuChecked then
		s.gpuChecked = true
		s.meter = { t = 0, n = 0 }
		task.delay(1.5, function()
			local m = s.meter
			s.meter = nil
			if scene ~= s or not m or m.n < 15 then return end
			if m.t / m.n > VIEW.SlowFrame then
				fxLow = true
				s.mode = nil
				updateBlur()
			end
		end)
	end
end

local function canShow()
	return scene ~= nil and isOpen and introOpen and adsOn()   -- [HowToPlay162] panneaux : ouverture du join seulement
		and (adsAllowed == true or not ADS.RespectPolicy)          -- [HowToPlay164] remis (était en commentaire)
		and shownNow() and joinKnown()
		and playerActive() and not serverSaysAfk() and boards() ~= nil
end

-- range un panneau : il glisse hors de l'écran vers SON côté (doux au départ, puis plus vite), puis
-- il est rangé. Rien ne disparaît d'un coup à l'écran.
local function slideOut(b, sl)
	if sl.leaving then return end
	sl.leaving = true
	local cam = workspace.CurrentCamera
	local w = cam and cam.ViewportSize.X or 1000
	sl.offX = { from = 0, to = (sl.side or 1) * w * 0.65, t0 = os.clock(), dur = VIEW.BoardExitTime,
		style = Enum.EasingStyle.Sine, dir = IN,
		done = function() if slots[b] == sl then park(b) end end }
end
local function hideSlot(b, animate)
	local sl = slots[b]
	if not sl then return end
	if not animate or not scene then park(b) return end
	slideOut(b, sl)
end
local function hideAll(animate)
	for b in pairs(slots) do hideSlot(b, animate) end
	updateBlur()
end

-- minuterie unique (relancée, pas de boucle) : panneaux rangés quand le joueur devient AFK (2 min)
local idleToken = 0
local function armIdle()
	idleToken += 1
	local my = idleToken
	local left = ADS.IdleLimit - (os.clock() - (lastInput or 0))
	task.delay(math.max(0.5, left), function()
		if my ~= idleToken or not visibleSlots() then return end
		if playerActive() then armIdle() else hideAll(true) end
	end)
end

-- place / déplace / range les panneaux selon l'état actuel.
-- animate = un panneau qui apparaît fait SA PROPRE petite montée (sinon il suit la fenêtre qui s'ouvre)
local function refresh(animate)
	if not canShow() then hideAll(true) return end
	local rects = computeRects()
	local now = os.clock()
	for _, b in ipairs({ boards() }) do
		if not slots[b] then parkCF[b] = parkCF[b] or b.CFrame end   -- pas encore déplacé = à sa place de rangement
		local rc, sl = rects[b], slots[b]
		if rc then
			if sl and not sl.leaving then
				sl.from, sl.to, sl.rt0 = rectNow(sl, now), rc, now                 -- l'écran a changé : rescale doux
			else
				slots[b] = { rect = rc, rest = 0, side = (b.Name == "AdBoardL") and -1 or 1,
					off = animate and { from = slidePx(), to = 0, t0 = now, dur = VIEW.OpenTime,
						style = EASE_BACK, dir = OUT } or nil }
			end
			hideFor(b, rc.hide)   -- [HowToPlay162] vue restreinte : pièces qui cachent ce panneau → invisibles (local)
		elseif sl and not sl.leaving and not sl.miss then
			-- [HowToPlay164] 1er échec (animation, taille pas encore finale…) : on garde le panneau et on
			--   recalcule dans 0,3 s ; il n'est rangé que si ça rate encore
			sl.miss = true
			task.delay(0.3, function() if slots[b] == sl and isOpen then refresh(true) end end)
		elseif sl then
			hideSlot(b, true)
		end
		if rc and slots[b] then slots[b].miss = nil end
	end
	updateBlur()
	if visibleSlots() then armIdle() end
end

-- ── la vue figée + petit mouvement de souris (BindToRenderStep SEULEMENT pendant l'ouverture) ──
local CAM_BIND = "HowToPlay164Cam"
local evaluate, sceneStop   -- [HowToPlay162] définis plus bas (utilisés par le filet de camStep)
local function camStep(dt)
	local s = scene
	local cam = workspace.CurrentCamera
	if not s or not cam then return end
	-- [HowToPlay162] 🛡️ filet : la fenêtre n'est plus vraiment à l'écran → fermeture
	-- [HowToPlay164] …en douceur : evaluate() attend 0,35 s (clignotement) puis ferme avec le vol de caméra ;
	--   pendant ces 0,35 s la vue reste posée (pas de saut)
	--   (jamais depuis CE pas de rendu : on ne débinde pas un render step depuis son propre appel → task.defer)
	if not isOpen then
		task.defer(function() if scene == s and not isOpen then sceneStop() end end)
		return
	end
	if not shownNow() and not HTP.evalQueued then
		HTP.evalQueued = true
		task.defer(function() HTP.evalQueued = false; evaluate() end)
	end
	-- une cinématique (PNJ, tutoriel, mort…) a pris la caméra : on la laisse faire
	if cam.CameraType ~= Enum.CameraType.Custom then return end
	local m = s.meter
	if m and dt then m.t += dt; m.n += 1 end
	local swayOn = UserInputService.MouseEnabled and (UserInputService.KeyboardEnabled or not UserInputService.TouchEnabled)
	local nx, ny = 0, 0
	if swayOn then
		local vp, mp = cam.ViewportSize, UserInputService:GetMouseLocation()
		nx = math.clamp(mp.X / math.max(vp.X, 1) * 2 - 1, -1, 1)
		ny = math.clamp(mp.Y / math.max(vp.Y, 1) * 2 - 1, -1, 1)
	end
	local k = 1 - math.exp(-(dt or 1 / 60) * VIEW.Speed)
	s.sx += (nx - s.sx) * k
	s.sy += (ny - s.sy) * k
	local pY, pP = VIEW.Yaw, VIEW.Pitch
	if s.pulled then pY, pP = VIEW.IntroSwayYaw, VIEW.IntroSwayPitch end   -- [HowToPlay162] plus doux : panneaux = décor
	local cf = s.base * CFrame.Angles(math.rad(-s.sy * pP), math.rad(-s.sx * pY), 0)
	-- [HowToPlay164] glisse douce (retour de l'intro après une coupure, ou retour à la vue normale)
	local gl = s.glide
	if gl then
		local a = math.clamp((os.clock() - gl.t0) / gl.dur, 0, 1)
		cf = gl.from:Lerp(cf, ease(a, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut))
		if a >= 1 then
			s.glide = nil
			if gl.after then task.defer(gl.after) end
		end
	end
	if s.pulled then HTP.introShown = true end
	cam.CFrame = cf   -- [HowToPlay162] caméra toujours « Custom » : la vue est posée APRÈS celle de Roblox
	s.last = cf
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	placeAll()
end

-- [HowToPlay162] 🧱 cherche une place LIBRE pour la caméra reculée : sphère lancée de la tête du joueur vers
--   l'arrière (direction de sa caméra). Les pièces invisibles ne gênent pas.
local function sweep(origin, dir, dist, params, ignore)
	for _ = 1, 6 do
		local hit = workspace:Spherecast(origin, VIEW.IntroRadius, dir * dist, params)
		if not hit then return dist end
		local p = hit.Instance
		if p:IsA("BasePart") and not p:IsA("Terrain") and (p.Transparency >= 0.9 or (not p.CanCollide and p.Transparency > 0.5)) then
			table.insert(ignore, p)
			params.FilterDescendantsInstances = ignore
		else
			return hit.Distance
		end
	end
	return 0
end
local function introBase(cam)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return nil end
	local head = char:FindFirstChild("Head")
	local focus = head and head.Position or (hrp.Position + Vector3.new(0, 1.5, 0))
	local zoom = math.clamp((cam.CFrame.Position - cam.Focus.Position).Magnitude, 4, 40)
	local look = cam.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.1 then flat = hrp.CFrame.LookVector * Vector3.new(1, 0, 1) end
	if flat.Magnitude < 0.1 then return nil end
	flat = flat.Unit
	local ignore = { char }
	local m = workspace:FindFirstChild(ADS.Model)
	if m then table.insert(ignore, m) end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = false     -- un décor sans collision cache aussi la vue
	-- [HowToPlay162] derrière le joueur, dans l'axe de sa caméra (on ne tourne PAS sur le côté) ; pas de place →
	--   un peu plus haut (22° → 30° → 38°, toujours en diagonale). Vraiment pas de place → nil : comportement
	--   d'avant (pas de recul, panneaux qui glissent).
	for _, pitch in ipairs(VIEW.IntroPitches) do
		local pr = math.rad(pitch)
		local lookDir = (flat * math.cos(pr) - Vector3.yAxis * math.sin(pr)).Unit
		local free = sweep(focus, -lookDir, VIEW.IntroDist + 3, params, ignore) - 3
		if free >= zoom + VIEW.IntroMinExtra then
			local d = math.min(VIEW.IntroDist, free)
			return CFrame.lookAt(focus - lookDir * d, focus), d, zoom
		end
	end
	return nil
end

-- [HowToPlay162] 🎬 la caméra AVANCE de la place reculée jusqu'à la caméra normale. La caméra normale est
--   rendue tout de suite (le joueur bouge, tourne) ; ce pas, juste après celui de Roblox, mélange les deux :
--   0 → 100 % en FlyTime (courbe douce : départ et arrivée sans à-coup). Les panneaux ne bougent pas : rangés à la fin, hors de l'écran.
local FLY_BIND = "HowToPlay164Fly"
local flyActive, flyTok = false, 0
local function cancelFly()
	if not flyActive then return end
	flyActive = false
	flyTok += 1
	pcall(function() RunService:UnbindFromRenderStep(FLY_BIND) end)
	if not isOpen then parkAll() end
end
local function startFly(fromCF)
	cancelFly()
	flyActive = true
	flyTok += 1
	local tok = flyTok
	local t0 = os.clock()
	RunService:BindToRenderStep(FLY_BIND, Enum.RenderPriority.Camera.Value + 2, function()
		if tok ~= flyTok then return end
		local cam = workspace.CurrentCamera
		local a = (os.clock() - t0 - VIEW.FlyDelay) / VIEW.FlyTime
		if not cam or cam.CameraType ~= Enum.CameraType.Custom or a >= 1 then cancelFly() return end
		-- [HowToPlay162] courbe de vitesse propre : v = 20·t·(1−t)³ → part de 0 (pas d'à-coup), vitesse max à 25 %,
		--   puis long freinage doux jusqu'à 0. Position = 1 − (1−t)⁴·(1+4t).
		local t = math.max(0, a)
		local u = 1 - t
		local e = 1 - u * u * u * u * (1 + 4 * t)
		cam.CFrame = fromCF:Lerp(cam.CFrame, e)
	end)
end

local function sceneStart()
	if scene then return true end
	local cam = workspace.CurrentCamera
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	-- seulement avec la caméra normale (pas pendant une autre cinématique : PNJ, tutoriel…)
	if not cam or not hum or hum.Health <= 0 or cam.CameraType ~= Enum.CameraType.Custom then return false end
	local blur = Instance.new("BlurEffect")
	blur.Name = "HowToPlayBlur164"
	blur.Size = 0
	blur.Parent = Lighting
	local dof = Instance.new("DepthOfFieldEffect")
	dof.Name = "HowToPlayFocus164"
	dof.Enabled = false               -- allumé seulement quand les panneaux sont là
	dof.FarIntensity = 0
	dof.NearIntensity = 0
	dof.InFocusRadius = VIEW.FocusRadius   -- [HowToPlay162] le flou commence juste derrière les panneaux
	dof.FocusDistance = 20
	dof.Parent = Lighting
	scene = { base = cam.CFrame, sx = 0, sy = 0, blur = blur, dof = dof, conns = {}, t0 = os.clock() }
	scene.normal = cam.CFrame   -- [HowToPlay164] vue normale (retour si les panneaux ne peuvent pas être posés)
	-- [HowToPlay162] ouverture du join : caméra reculée (si la place est libre)
	-- [HowToPlay164] …seulement si un panneau PEUT être montré (sinon ouverture normale : ni recul ni zoom)
	if introOpen and canShow() then
		local okI, cf, d, zoom = pcall(introBase, cam)
		if okI and cf then
			scene.base, scene.pulled = cf, true
			scene.maxDepth = d - zoom - 3
			local okR, rects = pcall(computeRects)
			local known = htp and htp.AbsoluteSize.X > 10   -- taille de la fenêtre pas encore connue → on garde
			if known and boards() and okR and type(rects) == "table" and next(rects) == nil then   -- (panneaux pas encore arrivés en streaming → on garde ; filet à 1 s)
				scene.base, scene.pulled, scene.maxDepth = scene.normal, nil, nil
			elseif HTP.introShown then
				-- déjà vue (coupure puis retour) : la caméra glisse en arrière au lieu de sauter
				scene.glide = { from = cam.CFrame, t0 = os.clock(), dur = 0.6 }
			end
		end
	end
	local ctr = getControls()
	if ctr then pcall(function() ctr:Disable() end) end
	hum:Move(Vector3.zero)
	RunService:BindToRenderStep(CAM_BIND, Enum.RenderPriority.Last.Value + 90, camStep)
	-- l'écran change (rotation du téléphone, fenêtre redimensionnée) → rescale doux
	local pending = false
	local function relayout()
		if pending then return end
		pending = true
		task.delay(0.15, function()
			pending = false
			if scene and isOpen then refresh(true) end
		end)
	end
	table.insert(scene.conns, cam:GetPropertyChangedSignal("ViewportSize"):Connect(relayout))
	table.insert(scene.conns, htp:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout))
	return true
end

-- vue + mouvements rendus TOUT DE SUITE (dès que la fenêtre commence à se fermer)
function sceneStop(noFly)
	local s = scene
	if not s then return end
	scene = nil
	RunService:UnbindFromRenderStep(CAM_BIND)
	for _, c in ipairs(s.conns) do c:Disconnect() end
	local ctr = getControls()
	if ctr then pcall(function() ctr:Enable() end) end
	for _, fx in ipairs({ s.blur, s.dof }) do
		local props = fx:IsA("BlurEffect") and { Size = 0 } or { FarIntensity = 0 }
		tween(fx, 0.2, props).Completed:Connect(function() fx:Destroy() end)
	end
	-- [HowToPlay162] la caméra n'a jamais quitté « Custom » : dès cette image, c'est celle de Roblox (rien à rendre).
	--   Caméra reculée → elle avance jusqu'à la caméra normale (panneaux laissés sur place).
	local cam = workspace.CurrentCamera
	if s.pulled and not noFly and s.last and cam and cam.CameraType == Enum.CameraType.Custom then
		startFly(s.last)
	end
end

-- la vue ne peut pas encore être figée (fin du chargement, perso pas encore là…) : on réessaie vite
local sceneTry = 0
local function ensureScene()
	sceneTry += 1
	local my = sceneTry
	local n = 0
	local function try()
		if my ~= sceneTry or not isOpen or scene then return end
		n += 1
		-- [HowToPlay162] 40 essais rapides (12 s), puis 1 essai toutes les 1,5 s tant que la fenêtre est ouverte
		if sceneStart() then refresh(true) else task.delay(n < 40 and 0.3 or 1.5, try) end
	end
	try()
end

-- ── SORTIE : la VRAIE fenêtre rapetisse doucement jusqu'à rien (aucune copie de ses éléments : rien ne
--    se déforme). Comme la fenêtre est déjà cachée par le script qui l'a fermée, son panneau intérieur est
--    posé le temps de l'animation (0,24 s) dans une coque identique (même place, même taille, même fond),
--    puis remis TOUJOURS dans la fenêtre. Les panneaux pub glissent hors de l'écran vers leur côté. ──
local exitShell, exitTok = nil, 0
local EXIT_BIND = "HowToPlay164Out"
local function restoreInner()
	if inner and htp and htp.Parent and inner.Parent ~= htp then inner.Parent = htp end
	if exitShell then exitShell:Destroy(); exitShell = nil end
end
local function cancelExit()
	exitTok += 1
	pcall(function() RunService:UnbindFromRenderStep(EXIT_BIND) end)
	restoreInner()
	frameRef, refLive = htp, false
end
local function startExit(fromPos)
	cancelExit()
	local tok = exitTok
	local ok = pcall(function()
		local shell = Instance.new("Frame")
		shell.Name = "HTP164_Exit"
		shell.BackgroundTransparency = 1
		shell.BorderSizePixel = 0
		shell.Active = false
		shell.AnchorPoint = htp.AnchorPoint
		shell.Position = fromPos
		shell.Size = htp.Size
		shell.ZIndex = htp.ZIndex
		-- le fond de la fenêtre (couleur, coins, contour) SANS ses enfants ni ses scripts
		local look = htp:Clone()
		for _, c in ipairs(look:GetChildren()) do
			if not (c:IsA("UICorner") or c:IsA("UIStroke") or c:IsA("UIGradient") or c:IsA("UIPadding")) then
				c:Destroy()
			end
		end
		look.Name = "Look"
		look.AnchorPoint = Vector2.new(0.5, 0.5)
		look.Position = UDim2.fromScale(0.5, 0.5)
		look.Size = UDim2.fromScale(1, 1)
		look.Visible = true
		look.Parent = shell
		local sc = Instance.new("UIScale")
		sc.Parent = shell
		shell.Parent = htpGui
		exitShell = shell
		inner.Parent = look
		tween(sc, flyActive and VIEW.IntroExitTime or VIEW.ExitTime, { Scale = 0 }, EASE_QUAD, IN)   -- [HowToPlay162]
	end)
	if not ok then restoreInner() end
	task.delay((flyActive and VIEW.IntroExitTime or VIEW.ExitTime) + 0.03, function()
		if tok == exitTok then restoreInner() end
	end)
	-- [HowToPlay162] caméra qui avance : les panneaux restent POSÉS dans le décor (rangés à la fin du vol)
	if flyActive then return end
	-- panneaux : la vue est déjà rendue → collés à l'écran pendant leur sortie
	refLive = true
	for b, sl in pairs(slots) do slideOut(b, sl) end
	if next(slots) then
		RunService:BindToRenderStep(EXIT_BIND, Enum.RenderPriority.Last.Value + 91, placeAll)
	end
	task.delay(VIEW.BoardExitTime + 0.05, function()
		if tok ~= exitTok then return end
		pcall(function() RunService:UnbindFromRenderStep(EXIT_BIND) end)
		refLive = false
		if not isOpen then parkAll() end
	end)
end

-- [HowToPlay164] nouveaux essais de placement après l'ouverture ; caméra reculée sans AUCUN panneau
--   après 1 s → elle revient doucement à la vue normale (ouverture normale)
function HTP.armRetries()
	HTP.retryTok += 1
	local my = HTP.retryTok
	for i, t in ipairs(ADS.RetryAt) do
		task.delay(t, function()
			if my ~= HTP.retryTok or not isOpen or not scene then return end
			if not visibleSlots() and canShow() then refresh(true) end
			local s = scene
			if i == #ADS.RetryAt and s and s.pulled and not s.glide and not visibleSlots() and s.normal then
				s.glide = { from = s.last or s.base, t0 = os.clock(), dur = 0.6, after = function()
					if scene ~= s then return end
					s.pulled, s.maxDepth = nil, nil
					if isOpen then refresh(true) end
				end }
				s.base = s.normal
			end
		end)
	end
end

local openTween = nil
local function doOpen()
	isOpen = true
	-- [HowToPlay162] 1re ouverture de la partie, au join → recul + panneaux ; ensuite : ouverture normale
	introOpen = (not introDone) and (os.clock() - scriptT0 < VIEW.IntroWindow)
	-- [HowToPlay164] introDone n'est plus posé ici : seulement à une VRAIE fermeture (voir doClose)
	cancelFly()
	cancelExit()    -- une sortie en cours est coupée net (le panneau revient dans la fenêtre)
	parkAll()
	frameRef, refLive = htp, false
	if openTween then openTween:Cancel() end
	-- comme Settings / Streak : la fenêtre monte un peu, avec un petit rebond ; les panneaux suivent
	htp.Position = LOW
	openTween = tween(htp, VIEW.OpenTime, { Position = CENTER }, EASE_BACK, OUT)
	applyJoinKind()
	if sceneStart() then refresh(false) else ensureScene() end
	HTP.armRetries()   -- [HowToPlay164]
end

local function doClose(animate)
	isOpen = false
	HTP.retryTok += 1
	-- [HowToPlay164] vraie fermeture (Play, X…) = intro terminée ; une coupure (autre menu, chargement) ne
	--   la consomme pas : à la réouverture, l'intro revient (en glissant)
	if animate then introDone = true end
	sceneTry += 1
	idleToken += 1
	local fromPos = htp.Position
	if openTween then openTween:Cancel(); openTween = nil end
	htp.Position = CENTER                -- remise à sa place pour les autres scripts
	sceneStop()
	if animate and htpGui and htpGui.Parent then
		startExit(fromPos)
	else
		cancelExit()
		if not flyActive then parkAll() end   -- [HowToPlay162] pendant le vol : rangés à la fin
	end
end

-- ouverture / fermeture : SANS délai (fermeture = vue et mouvements rendus à l'instant)
function evaluate()
	local now = shownNow()
	if now and not isOpen then
		doOpen()
	elseif not now and isOpen then
		-- vraie fermeture (Play, Tutorial, bouton du haut…) → animation ; sinon (intro) → rangé net
		local real = htp ~= nil and htp.Parent ~= nil and not htp.Visible
		if real or not htp or not htp:IsDescendantOf(playerGui) then
			HTP.suspendTok += 1
			doClose(real)
			return
		end
		-- [HowToPlay164] coupure (fenêtre cachée par un autre menu, écran de chargement…) : 0,35 s de
		--   tolérance ; revenue avant → rien n'a bougé. Un seul délai à la fois (appelé à chaque image).
		if HTP.suspended then return end
		HTP.suspended = true
		HTP.suspendTok += 1
		local my = HTP.suspendTok
		task.delay(0.35, function()
			if my ~= HTP.suspendTok then return end
			HTP.suspended = false
			if isOpen and not shownNow() then doClose(false) end
		end)
	elseif now and HTP.suspended then
		HTP.suspended = false   -- [HowToPlay164] revenue à temps : on continue comme si de rien n'était
		HTP.suspendTok += 1
	end
end

local function onInput()
	lastInput = os.clock()
	if serverSaysAfk() then return end   -- le serveur repasse « actif » ~0,1 s après : son signal relance
	if isOpen and scene and not visibleSlots() and canShow() then refresh(true) end
end

-- ═══════════════════════════════ DÉMARRAGE ═══════════════════════════════
local function setup()
	local gui = playerGui:WaitForChild("How to Play", 60)
	htp = gui and gui:WaitForChild("HtpButton2", 30)
	inner = htp and htp:WaitForChild("HtpButton", 30)
	if not inner or inner:GetAttribute("HTP164") then return end
	inner:SetAttribute("HTP164", true)
	HTP.safeArea()   -- [HowToPlay164] crée tout de suite la mesure de la zone de sécurité (prête à l'ouverture)
	htpGui = gui
	frameRef = htp

	local f1 = inner:WaitForChild("Frame", 10)
	if f1 then fixCard1(f1) end
	local sf = inner:FindFirstChild("ScrollingFrame")
	if sf and sf:IsA("GuiObject") and #sf:GetChildren() == 0 then sf.Visible = false end
	style3D(inner:FindFirstChild("ShopToggle"))
	style3D(inner:FindFirstChild("TUTORIAL"))

	-- place de rangement des panneaux (avant tout déplacement)
	for _, b in ipairs({ boards() }) do parkCF[b] = parkCF[b] or b.CFrame end

	htp:GetPropertyChangedSignal("Visible"):Connect(evaluate)
	htp.AncestryChanged:Connect(function() evaluate() end)   -- [HowToPlay162]
	inner:GetPropertyChangedSignal("Visible"):Connect(evaluate)
	gui:GetPropertyChangedSignal("Enabled"):Connect(evaluate)
	playerGui:GetAttributeChangedSignal("LoaderRevealed"):Connect(evaluate)
	playerGui.ChildRemoved:Connect(function(c) if c.Name == "LoadingScreen" then evaluate() end end)
	gui.AncestryChanged:Connect(function()
		if not gui:IsDescendantOf(playerGui) and isOpen then doClose(false) end
	end)

	workspace:GetAttributeChangedSignal("HowToPlayAds"):Connect(function()
		if isOpen then refresh(true) end
	end)
	-- [HowToPlay162] 📺 StreamingEnabled : le modèle des panneaux (et ses 2 panneaux) peut arriver APRÈS
	--   l'ouverture → son arrivée relance le placement (avant : plus rien, panneaux absents au début)
	local function watchAds(m)
		if m.Name ~= ADS.Model then return end
		local function arrived()
			if not boards() then return end
			for _, b in ipairs({ boards() }) do parkCF[b] = parkCF[b] or b.CFrame end
			if isOpen then refresh(true) end
		end
		m.ChildAdded:Connect(function() task.defer(arrived) end)
		task.defer(arrived)
	end
	workspace.ChildAdded:Connect(watchAds)
	local adsNow = workspace:FindFirstChild(ADS.Model)
	if adsNow then watchAds(adsNow) end
	-- 💤 le serveur dit AFK → rangés ; il redit « actif » (vraie action) → ils peuvent revenir
	player:GetAttributeChangedSignal("IdleAFK"):Connect(function()
		if isOpen then refresh(true) end
	end)
	player:GetAttributeChangedSignal("JoinedByTeleport"):Connect(function()
		applyJoinKind()
		if isOpen then refresh(true) end
	end)
	player.CharacterAdded:Connect(function()
		if not isOpen then return end
		hideAll(false)
		cancelFly()
		sceneStop(true)   -- [HowToPlay162] réapparition : pas de vol de caméra
		ensureScene()
	end)
	evaluate()
end

-- 🛡️ VRAIE action seulement (même règle que PlayerCount154) : touche, clic, doigt, molette, bouton de
--    manette, stick poussé franchement, souris bougée d'au moins 30 px.
--    PAS : le focus de la fenêtre, un micro-mouvement de souris, un stick qui dérive, les capteurs.
local UIT = Enum.UserInputType
local mouseAcc, mouseAt, mousePos = 0, 0, nil
local function isGamepad(t) return t.Name:sub(1, 7) == "Gamepad" end
UserInputService.InputBegan:Connect(function(input)
	local t = input.UserInputType
	if t == UIT.Keyboard or t == UIT.MouseButton1 or t == UIT.MouseButton2 or t == UIT.MouseButton3
		or t == UIT.Touch then
		onInput()
	elseif isGamepad(t) and input.KeyCode ~= Enum.KeyCode.Thumbstick1 and input.KeyCode ~= Enum.KeyCode.Thumbstick2 then
		onInput()
	end
end)
UserInputService.InputChanged:Connect(function(input)
	local t = input.UserInputType
	if t == UIT.MouseWheel or t == UIT.Touch then
		onInput()
	elseif t == UIT.MouseMovement then
		-- Delta (souris bloquée au centre) ou écart de position (souris libre) ; le 1er événement après
		-- 1,5 s de calme ne compte pas (un « saut » au retour du focus n'est pas une preuve)
		local now = os.clock()
		local pos = Vector2.new(input.Position.X, input.Position.Y)
		if now - mouseAt > 1.5 then mouseAcc = 0; mousePos = nil end
		local d = input.Delta.Magnitude
		if mousePos then d = math.max(d, (pos - mousePos).Magnitude) else d = 0 end
		mousePos, mouseAt = pos, now
		mouseAcc += d
		if mouseAcc >= 30 then mouseAcc = 0; onInput() end
	elseif isGamepad(t) then
		local k = input.KeyCode
		if (k == Enum.KeyCode.Thumbstick1 or k == Enum.KeyCode.Thumbstick2) and input.Position.Magnitude > 0.6 then
			onInput()
		elseif (k == Enum.KeyCode.ButtonL2 or k == Enum.KeyCode.ButtonR2) and input.Position.Z > 0.6 then
			onInput()
		end
	end
end)

-- Roblox décide qui peut voir des pubs (âge, pays…) : sinon, aucun panneau
task.spawn(function()
	local ok, info = pcall(function()
		return game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(player)
	end)
	adsAllowed = ok and type(info) == "table" and info.AreAdsAllowed ~= false
	if isOpen then refresh(true) end
end)

task.spawn(setup)
