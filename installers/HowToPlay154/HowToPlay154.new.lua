-- 📘 [HowToPlay154] How to Play : même apparence qu'avant + texte corrigé + boutons 3D + 2 panneaux pub
--  154 (après les tests de la 153) :
--    • GPU : UN SEUL effet de flou allumé à la fois (avant : flou + flou de profondeur allumés ensemble).
--      Le flou de profondeur (cher) n'existe QUE pendant que les panneaux sont là. Si l'appareil ralentit
--      quand même (images/s qui baissent), il est coupé pour le reste de la session (le décor reste net) ;
--    • panneaux au format 16:9 exact (12 × 6,75 studs) : l'image remplit tout, plus de bande en haut/bas ;
--    • panneaux plus grands (marges plus petites mais toujours là) ;
--    • boutons Play / Tutorial : plus aucun contour (le relief vient seulement du socle) ;
--    • statut AFK fiable : une vraie action est demandée (touche, clic, doigt, vrai mouvement de souris
--      ou de stick). Le focus de la fenêtre, un micro-mouvement ou un stick qui « dérive » ne comptent pas.
--      Si le serveur dit AFK (attribut IdleAFK, ex. juste après un reload AFK) → aucun panneau.
--      Fenêtre/app en arrière-plan → panneaux rangés.
--
--  Ce script NE MODIFIE PAS les scripts du How to Play. Il travaille sur la copie dans PlayerGui :
--    • carte « 1. Earn Points » : les 5 lignes sont corrigées, alignées et à la MÊME taille (la plus
--      grande qui rentre). Titres, cartes 2 et 3, icônes, couleurs et coins : exactement comme avant ;
--    • boutons Play / Tutorial : style 3D des Settings (socle + appui), MÊMES couleurs, MÊME dégradé,
--      MÊMES coins arrondis qu'avant (on garde leurs propres objets). Le clic fait la même chose qu'avant ;
--    • le ScrollingFrame vide (sa barre faisait un trait à droite de la carte 1) est caché.
--
--  🎥 PENDANT QUE LA FENÊTRE EST OUVERTE (comme la caméra du PNJ Santa) :
--    • la vue ne peut plus tourner et le perso ne bouge plus (sinon on pourrait se décaler et voir
--      que les panneaux sont des parts) ; sur PC, la vue suit TRÈS légèrement la souris ;
--    • le fond est flou (le zoom reste celui de UIFocus). Quand les panneaux pub sont là, le flou devient
--      un flou de profondeur : le décor est flou mais les panneaux restent NETS (une pub floue ne compte pas).
--    Tout est rendu à la fermeture.
--
--  📺 PANNEAUX PUB (règles Roblox respectées) :
--    • 2 vrais panneaux Roblox (AdGui, IMAGE seulement, 12 × 6,75 studs = 16:9, taille valide, sans cadre)
--      posés par l'installeur dans Studio, rangés loin dans le ciel. Ce script les déplace CHEZ CE JOUEUR
--      SEULEMENT (changement local) : les autres joueurs ne les voient jamais à côté de lui ;
--    • à plat face à l'écran, centrés dans l'espace libre de chaque côté avec des marges (jamais collés
--      à la fenêtre ni au bord de l'écran) ; leur taille suit l'écran (PC, mobile, fenêtre redimensionnée)
--      avec une animation douce ;
--    • seulement si : fenêtre ouverte, joueur actif (VRAIE action dans la dernière minute), PAS AFK pour
--      le serveur (après un reload AFK : AFK jusqu'à une vraie action), jeu au premier plan, Roblox
--      autorise les pubs pour lui, rien ne cache le panneau ;
--    • rangés à la fermeture ou après 60 s sans rien toucher (ils reviennent au premier mouvement).
--  Couper les pubs sans désinstaller : ADS.Enabled = false ci-dessous,
--  ou en direct : workspace:SetAttribute("HowToPlayAds", false).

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
	Model = "HowToPlayAds154",
	IdleLimit = 60,          -- s sans rien toucher → panneaux rangés
	MinAfterJoin = 12,       -- s : jamais de pub juste après l'arrivée (le temps de savoir si c'est un reload AFK)
	Margin = 0.06,           -- marge de chaque côté = 6 % de l'espace libre…
	MarginMinY = 0.03,       -- …et au moins 3 % de la hauteur d'écran (jamais collé)
	MaxHeight = 0.62,        -- au plus 62 % de la hauteur d'écran
	MinWidthPx = 110,        -- plus petit à l'écran → pas de panneau de ce côté
	MinScreenShare = 0.03,   -- au moins 3 % de l'écran (Roblox : 1,5 % pour compter une vue)
	MinDepth = 6, MaxDepth = 90,   -- panneaux 12 studs : un peu plus loin sur les petits écrans
	ShowTime = 0.45, MoveTime = 0.35, HideTime = 0.25,
}
local VIEW = {
	Yaw = 1.6, Pitch = 1.0, Speed = 4,  -- mouvement de la vue avec la souris (PC), en degrés : comme Santa
	Blur = 18,                           -- même flou que UIFocus quand il n'y a pas de panneaux
	DepthBlur = 0.75,                    -- flou de profondeur quand les panneaux sont là
	FadeTime = 0.3,
	-- 🛡️ garde GPU : flou de profondeur coupé si, avec lui, l'image dure plus de 1/48 s ET 25 % de plus
	SlowFrame = 1 / 48, SlowRatio = 1.25,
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
		clickSound.Name = "HTP154_Click"
		clickSound.SoundId = CLICK_SOUND_ID
		clickSound.Volume = 0.5
		clickSound.Parent = SoundService
	end
	SoundService:PlayLocalSound(clickSound)
end

local function style3D(btn)
	if not (btn and btn:IsA("GuiButton")) or btn:FindFirstChild("HTP154_Face") then return end
	local depth = 5
	local corner = btn:FindFirstChildOfClass("UICorner")
	local grad = btn:FindFirstChildOfClass("UIGradient")
	local stroke = btn:FindFirstChildOfClass("UIStroke")
	local label = btn:FindFirstChildOfClass("TextLabel")
	local base = stroke and stroke.Color or Color3.fromRGB(16, 164, 0)
	local edgeColor = Color3.new(base.R * 0.62, base.G * 0.62, base.B * 0.62)

	-- socle (plus foncé, dessous) — [HowToPlay154] SANS contour
	local edge = Instance.new("Frame")
	edge.Name = "HTP154_Edge"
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
	face.Name = "HTP154_Face"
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
	if stroke then stroke.Enabled = false end   -- [HowToPlay154] contour d'origine caché (remis à la désinstallation : c'est la copie du joueur)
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

-- ═══════════════════════════════ 3) VUE + PANNEAUX PUB ═══════════════════════════════
local htp, inner
local joinedAt = os.clock()
local lastInput = nil          -- jamais touché → pas de pub
local adsAllowed = nil         -- PolicyService
local focused = true           -- jeu au premier plan (fenêtre / app)

local function menuOpen()
	return htp ~= nil and htp.Parent ~= nil and htp.Visible and inner ~= nil and inner.Visible
end
local function adsOn()
	return ADS.Enabled and workspace:GetAttribute("HowToPlayAds") ~= false
end
-- 💤 AFK pour le serveur (PlayerCount154 : AFK dès l'arrivée par reload AFK, jusqu'à une vraie action)
local function serverSaysAfk()
	return player:GetAttribute("IdleAFK") == true
end
-- arrivé par reload AFK (repère du système de checkpoints) et PAS ENCORE de vraie action depuis
local function afkReloadPending()
	return player:GetAttribute("AfkReloadAt") ~= nil and lastInput == nil
end
local function playerActive()
	return focused and lastInput ~= nil and (os.clock() - lastInput) < ADS.IdleLimit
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

local scene = nil      -- { base, last, sx, sy, blur, dof, conns }
local boardsShown = {} -- [part] = true
local parkCF = {}
local gen = 0

local function tween(obj, t, props, style, dir)
	local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function boards()
	local m = workspace:FindFirstChild(ADS.Model)
	local l = m and m:FindFirstChild("AdBoardL")
	local r = m and m:FindFirstChild("AdBoardR")
	if l and r and l:IsA("BasePart") and r:IsA("BasePart") then return l, r end
	return nil
end

-- flou : normal (comme UIFocus) sans panneaux ; flou de PROFONDEUR (panneaux nets) avec panneaux.
-- [HowToPlay154] GPU : un effet éteint (Enabled = false) ne coûte rien → UN SEUL allumé à la fois
-- (les deux seulement pendant le fondu de 0,3 s).
local fxLow = false     -- appareil trop juste : plus de flou de profondeur jusqu'à la fin de la session
local function fade(fx, prop, value)
	if not fx or not fx.Parent then return end
	local tok = (fx:GetAttribute("HTP154Tok") or 0) + 1
	fx:SetAttribute("HTP154Tok", tok)
	if value > 0 then fx.Enabled = true end
	tween(fx, VIEW.FadeTime, { [prop] = value }).Completed:Connect(function()
		if value <= 0 and fx.Parent and fx:GetAttribute("HTP154Tok") == tok then fx.Enabled = false end
	end)
end
local function setBlurMode(withBoards, focusDist)
	if not scene then return end
	local depth = withBoards and not fxLow
	if focusDist then scene.dof.FocusDistance = focusDist end
	fade(scene.blur, "Size", withBoards and 0 or VIEW.Blur)
	fade(scene.dof, "FarIntensity", depth and VIEW.DepthBlur or 0)
	if depth then scene.watchGpu() end
end

-- où mettre chaque panneau (nil = pas de place de ce côté)
local function targets()
	local cam = workspace.CurrentCamera
	if not (scene and cam and htp) then return {} end
	local l, r = boards()
	if not l then return {} end
	local vp = cam.ViewportSize
	local tl = GuiService:GetGuiInset()                                         -- barre du haut / encoche
	local left, right = tl.X + htp.AbsolutePosition.X, tl.X + htp.AbsolutePosition.X + htp.AbsoluteSize.X
	local midY = tl.Y + htp.AbsolutePosition.Y + htp.AbsoluteSize.Y / 2         -- en pixels d'écran
	local base = scene.base
	local look, up = base.LookVector, base.UpVector
	local pxToStud = 2 * math.tan(math.rad(cam.FieldOfView) / 2) / vp.Y          -- à 1 stud de profondeur
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character, workspace:FindFirstChild(ADS.Model) }
	params.RespectCanCollide = true

	-- rayon depuis la caméra FIXE (sans le petit mouvement de souris)
	local function ray(px, py)
		local x = (px / vp.X) * 2 - 1
		local y = 1 - (py / vp.Y) * 2
		local h = math.tan(math.rad(cam.FieldOfView) / 2)
		local dir = (look + base.RightVector * (x * h * vp.X / vp.Y) + up * (y * h)).Unit
		return base.Position, dir
	end

	local out = {}
	for i, gap in ipairs({ { 0, left }, { right, vp.X } }) do
		local b = (i == 1) and l or r
		local margin = math.max((gap[2] - gap[1]) * ADS.Margin, vp.Y * ADS.MarginMinY)
		local wPx = math.min((gap[2] - gap[1]) - 2 * margin, vp.Y * ADS.MaxHeight * (b.Size.X / b.Size.Y))
		local hPx = wPx * b.Size.Y / b.Size.X
		if wPx >= ADS.MinWidthPx and (wPx * hPx) / (vp.X * vp.Y) >= ADS.MinScreenShare then
			local depth = b.Size.X / (wPx * pxToStud)   -- taille Studio fixe (valide) : on règle la profondeur
			if depth >= ADS.MinDepth and depth <= ADS.MaxDepth then
				local cx = (gap[1] + gap[2]) / 2
				local o, d = ray(cx, midY)
				local pos = o + d * (depth / d:Dot(look))
				-- rien ne doit cacher la pub : centre + 4 coins vérifiés jusqu'au panneau
				local free = true
				for _, pt in ipairs({ { 0, 0 }, { -0.45, -0.45 }, { 0.45, -0.45 }, { -0.45, 0.45 }, { 0.45, 0.45 } }) do
					local ro, rd = ray(cx + pt[1] * wPx, midY + pt[2] * hPx)
					local dist = depth / rd:Dot(look)
					if workspace:Raycast(ro, rd * (dist + 0.5), params) then free = false break end
				end
				if free then
					-- À PLAT face à l'écran (parallèle à l'écran, pas tourné vers la caméra)
					out[b] = { cf = CFrame.lookAt(pos, pos - look, up), depth = depth, push = look * depth * 0.35 }
				end
			end
		end
	end
	return out
end

local function park(b)
	boardsShown[b] = nil
	if parkCF[b] then b.CFrame = parkCF[b] end
end

local function hideBoards(instant)
	local any = false
	for b in pairs(boardsShown) do
		any = true
		if instant or not scene then
			park(b)
		else
			local back = scene.base.LookVector * 4
			local tw = tween(b, ADS.HideTime, { CFrame = b.CFrame + back }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			local my = gen
			tw.Completed:Connect(function() if my == gen or not scene then park(b) end end)
			boardsShown[b] = nil
		end
	end
	if any then setBlurMode(false) end
end

local function canShow()
	return scene ~= nil and adsOn() and adsAllowed == true and menuOpen() and playerActive()
		and not serverSaysAfk() and not afkReloadPending()
		and os.clock() - joinedAt >= ADS.MinAfterJoin and boards() ~= nil
end

-- place / déplace (animation douce) les panneaux selon l'écran actuel
local function layoutBoards()
	if not canShow() then hideBoards(false) return end
	gen += 1
	local t = targets()
	local focus
	for _, b in ipairs({ boards() }) do
		parkCF[b] = parkCF[b] or b.CFrame
		local tg = t[b]
		if tg then
			focus = focus and math.min(focus, tg.depth) or tg.depth
			if boardsShown[b] then
				tween(b, ADS.MoveTime, { CFrame = tg.cf })                       -- l'écran a changé : rescale doux
			else
				b.CFrame = tg.cf + tg.push                                          -- arrive de plus loin (petit → grand)
				tween(b, ADS.ShowTime, { CFrame = tg.cf }, Enum.EasingStyle.Back)
				boardsShown[b] = true
			end
		elseif boardsShown[b] then
			park(b)
		end
	end
	if focus then setBlurMode(true, focus) else setBlurMode(false) end
end

-- minuterie unique (relancée, pas de boucle) : panneaux rangés après 60 s sans rien toucher
local idleToken = 0
local function armIdle()
	idleToken += 1
	local my = idleToken
	local left = ADS.IdleLimit - (os.clock() - (lastInput or 0))
	task.delay(math.max(0.5, left), function()
		if my ~= idleToken or not next(boardsShown) then return end
		if playerActive() then armIdle() else hideBoards(false) end
	end)
end

-- ── la vue figée + petit mouvement de souris (BindToRenderStep SEULEMENT pendant l'ouverture) ──
local CAM_BIND = "HowToPlay154Cam"
local function camStep(dt)
	local s = scene
	local cam = workspace.CurrentCamera
	if not s or not cam then return end
	local m = s.meter                 -- [HowToPlay154] mesure de la durée des images (seulement fenêtre ouverte)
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
	local cf = s.base * CFrame.Angles(math.rad(-s.sy * VIEW.Pitch), math.rad(-s.sx * VIEW.Yaw), 0)
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = cf
	s.last = cf
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end

local function sceneStart()
	if scene then return end
	local cam = workspace.CurrentCamera
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	-- seulement avec la caméra normale (pas pendant une autre cinématique : PNJ, tutoriel…)
	if not cam or not hum or hum.Health <= 0 or cam.CameraType ~= Enum.CameraType.Custom then return end
	local blur = Instance.new("BlurEffect")
	blur.Name = "HowToPlayBlur154"
	blur.Size = 0
	blur.Parent = Lighting
	local dof = Instance.new("DepthOfFieldEffect")
	dof.Name = "HowToPlayFocus154"
	dof.Enabled = false               -- [HowToPlay154] allumé seulement quand les panneaux sont là
	dof.FarIntensity = 0
	dof.NearIntensity = 0
	dof.InFocusRadius = 3
	dof.FocusDistance = 20
	dof.Parent = Lighting
	scene = { base = cam.CFrame, sx = 0, sy = 0, blur = blur, dof = dof, conns = {} }
	-- 🛡️ [HowToPlay154] garde GPU : durée moyenne des images AVANT (flou simple) puis AVEC le flou de
	--    profondeur. Plus lent que 1/48 s ET +25 % → coupé pour toute la session (décor net, panneaux nets).
	local sc = scene
	sc.meter = nil
	task.delay(0.7, function() if scene == sc and not sc.baseDt then sc.meter = { t = 0, n = 0 } end end)
	sc.watchGpu = function()
		if sc.gpuChecked or fxLow then return end
		sc.gpuChecked = true
		local m = sc.meter
		sc.baseDt = (m and m.n >= 15) and (m.t / m.n) or nil
		sc.meter = { t = 0, n = 0 }
		task.delay(1.5, function()
			local w = sc.meter
			sc.meter = nil
			if scene ~= sc or not w or w.n < 15 then return end
			local dtNow = w.t / w.n
			if dtNow > VIEW.SlowFrame and (sc.baseDt == nil or dtNow > sc.baseDt * VIEW.SlowRatio) then
				fxLow = true
				if next(boardsShown) then setBlurMode(true) end
			end
		end)
	end
	tween(blur, VIEW.FadeTime, { Size = VIEW.Blur })
	local ctr = getControls()
	if ctr then pcall(function() ctr:Disable() end) end
	hum:Move(Vector3.zero)
	RunService:BindToRenderStep(CAM_BIND, Enum.RenderPriority.Last.Value + 90, camStep)
	-- l'écran change (rotation du téléphone, fenêtre redimensionnée, zoom UIFocus) → rescale doux
	local pending = false
	local function relayout()
		if pending then return end
		pending = true
		task.delay(0.15, function()
			pending = false
			if scene and next(boardsShown) then layoutBoards() end
		end)
	end
	table.insert(scene.conns, cam:GetPropertyChangedSignal("ViewportSize"):Connect(relayout))
	table.insert(scene.conns, cam:GetPropertyChangedSignal("FieldOfView"):Connect(relayout))
	table.insert(scene.conns, htp:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout))
end

local function sceneStop()
	local s = scene
	if not s then return end
	hideBoards(true)
	gen += 1
	scene = nil
	RunService:UnbindFromRenderStep(CAM_BIND)
	for _, c in ipairs(s.conns) do c:Disconnect() end
	local ctr = getControls()
	if ctr then pcall(function() ctr:Enable() end) end
	for _, fx in ipairs({ s.blur, s.dof }) do
		local props = fx:IsA("BlurEffect") and { Size = 0 } or { FarIntensity = 0 }
		tween(fx, 0.2, props).Completed:Connect(function() fx:Destroy() end)
	end
	-- caméra rendue, SAUF si un autre script l'a prise entre-temps (tutoriel, PNJ…)
	task.defer(function()
		local cam = workspace.CurrentCamera
		if cam and cam.CameraType == Enum.CameraType.Scriptable and s.last
			and (cam.CFrame.Position - s.last.Position).Magnitude < 0.05 then
			cam.CameraType = Enum.CameraType.Custom
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if hum then cam.CameraSubject = hum end
		end
	end)
end

-- ouverture / fermeture (petit délai : le How to Play se cache/réaffiche parfois en une image)
local menuToken = 0
local function onMenuChanged()
	menuToken += 1
	local my = menuToken
	task.delay(menuOpen() and 0.1 or 0.25, function()
		if my ~= menuToken then return end
		if menuOpen() then
			sceneStart()
			-- caméra pas encore normale (fin du loader, perso pas encore là) : on réessaie un peu plus tard
			local tries = 0
			local function retry()
				if scene or my ~= menuToken or not menuOpen() or tries >= 20 then return end
				tries += 1
				sceneStart()
				if not scene then task.delay(0.5, retry) end
			end
			if not scene then task.delay(0.5, retry) end
			-- après le zoom de UIFocus et le rebond d'entrée de la fenêtre
			task.delay(1.4, function()
				if my == menuToken and scene and not next(boardsShown) then layoutBoards(); if next(boardsShown) then armIdle() end end
			end)
		else
			sceneStop()
		end
	end)
end

local function onInput()
	lastInput = os.clock()
	if serverSaysAfk() then return end   -- le serveur repasse « actif » ~0,1 s après : onAfkChanged relance
	if scene and not next(boardsShown) and canShow() then
		layoutBoards()
		if next(boardsShown) then armIdle() end
	end
end

-- ═══════════════════════════════ DÉMARRAGE ═══════════════════════════════
local function setup()
	local gui = playerGui:WaitForChild("How to Play", 60)
	htp = gui and gui:WaitForChild("HtpButton2", 30)
	inner = htp and htp:WaitForChild("HtpButton", 30)
	if not inner or inner:GetAttribute("HTP154") then return end
	inner:SetAttribute("HTP154", true)

	local f1 = inner:WaitForChild("Frame", 10)
	if f1 then fixCard1(f1) end
	local sf = inner:FindFirstChild("ScrollingFrame")
	if sf and sf:IsA("GuiObject") and #sf:GetChildren() == 0 then sf.Visible = false end
	style3D(inner:FindFirstChild("ShopToggle"))
	style3D(inner:FindFirstChild("TUTORIAL"))

	htp:GetPropertyChangedSignal("Visible"):Connect(onMenuChanged)
	inner:GetPropertyChangedSignal("Visible"):Connect(onMenuChanged)
	player:GetAttributeChangedSignal("AfkReloadAt"):Connect(function()
		if afkReloadPending() then hideBoards(false) end
	end)
	-- 💤 le serveur dit AFK → rangés ; il redit « actif » (vraie action) → ils peuvent revenir
	player:GetAttributeChangedSignal("IdleAFK"):Connect(function()
		if serverSaysAfk() then hideBoards(false)
		elseif scene and not next(boardsShown) and canShow() then
			layoutBoards()
			if next(boardsShown) then armIdle() end
		end
	end)
	workspace:GetAttributeChangedSignal("HowToPlayAds"):Connect(function()
		if not adsOn() then hideBoards(false) end
	end)
	player.CharacterAdded:Connect(function()
		if scene then sceneStop() end
		onMenuChanged()
	end)
	onMenuChanged()
end

-- 🛡️ [HowToPlay154] VRAIE action seulement (même règle que PlayerCount154) : touche, clic, doigt,
--    molette, bouton de manette, stick poussé franchement, souris bougée d'au moins 30 px.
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
-- jeu en arrière-plan (autre fenêtre, app mise de côté) : personne ne regarde → panneaux rangés
UserInputService.WindowFocusReleased:Connect(function()
	focused = false
	hideBoards(false)
end)
UserInputService.WindowFocused:Connect(function() focused = true end)

-- Roblox décide qui peut voir des pubs (âge, pays…) : sinon, aucun panneau
task.spawn(function()
	local ok, info = pcall(function()
		return game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(player)
	end)
	adsAllowed = ok and type(info) == "table" and info.AreAdsAllowed ~= false
end)

task.spawn(setup)
