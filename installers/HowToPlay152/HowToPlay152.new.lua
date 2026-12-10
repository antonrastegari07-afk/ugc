-- 📘 [HowToPlay152] How to Play refait : même look (panneau bleu, titre vert, icônes)
--    + texte corrigé et rangé + boutons au style des Settings + 2 panneaux pub à côté.
--
--  Ce script NE MODIFIE PAS les scripts du How to Play. Il travaille sur la copie de
--  l'interface dans PlayerGui, pendant la partie :
--    • il cache les 3 anciennes cartes (Frame, Frame2, Frame3) et le ScrollingFrame vide,
--      puis met à leur place des cartes neuves (copiées des anciennes : même couleur,
--      même coin arrondi, même contour, mêmes icônes) ;
--    • il habille les boutons « Play » et « Tutorial » au style 3D des Settings
--      (socle + dessus en dégradé + enfoncement au clic). Leurs scripts restent les mêmes :
--      le clic fait toujours exactement la même chose qu'avant.
--  Désinstaller = supprimer ce script → au prochain test, l'ancien How to Play revient tel quel.
--
--  📺 PANNEAUX PUB (le « compromis » choisi) :
--    • 2 vrais panneaux Roblox (AdGui, IMAGE seulement, pas de vidéo, 9 × 6,2 studs = taille
--      valide) posés par l'installeur dans Studio. À l'ouverture, ils sont placés UNE fois dans
--      le monde 3D, à gauche et à droite de la fenêtre (ils ne suivent PAS la caméra).
--    • Seulement si : la fenêtre est ouverte, le joueur a touché à son clavier/souris/écran
--      dans la dernière minute, il n'est PAS arrivé par un reload AFK, et Roblox autorise
--      les pubs pour lui (PolicyService).
--    • Retirés dès que la fenêtre se ferme ou après 60 s sans rien toucher.
--    • Déplacement local (que pour ce joueur), panneaux sans collision, invisibles aux raycasts,
--      jamais derrière un mur ni sous l'interface (règle Roblox : rien ne doit cacher la pub).
--  Couper les pubs sans désinstaller : ADS.Enabled = false ci-dessous,
--  ou en direct : workspace:SetAttribute("HowToPlayAds", false).

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- [HowToPlay152] réglages des panneaux pub
local ADS = {
	Enabled = true,
	IdleLimit = 60,        -- secondes sans rien toucher → panneaux retirés
	MinDistance = 6,       -- jamais plus près que ça de la caméra (studs)
	MaxDistance = 60,      -- jamais plus loin
	MinWidthPx = 110,      -- trop petit à l'écran (petit téléphone) → pas de panneau de ce côté
	MinScreenShare = 0.03, -- au moins 3 % de l'écran (Roblox exige 1,5 % pour compter une vue)
	MaxHeight = 0.55,      -- au plus 55 % de la hauteur d'écran
	CenterY = 0.45,        -- un peu au-dessus du centre (laisse le joystick mobile libre)
	Ratio = 9 / 6.2084,    -- format des panneaux (même que tes panneaux pub de la map)
	OpenDelay = 1.6,       -- attend la fin du rebond d'entrée de la fenêtre
}

local CLICK_SOUND_ID = "rbxassetid://8816939097" -- même son de clic que tes autres boutons
local GOLD = "rgb(255, 215, 0)"
local TITLE_GREEN = Color3.fromRGB(86, 237, 118)
local WHITE = Color3.new(1, 1, 1)
local COL = {   -- dessus, dessous, socle (même recette que les Settings)
	green  = { Color3.fromRGB(40, 185, 80),  Color3.fromRGB(12, 115, 42), Color3.fromRGB(8, 65, 25) },
	orange = { Color3.fromRGB(255, 196, 60), Color3.fromRGB(245, 140, 20), Color3.fromRGB(150, 72, 8) },
}

local function g(s) return '<font color="' .. GOLD .. '">' .. s .. "</font>" end

-- ═══════════════════════════════ 1) LES CARTES ═══════════════════════════════
local CARDS = {
	{ from = "Frame", name = "HTP152_Earn", pos = UDim2.fromScale(0.0136, 0.035), size = UDim2.fromScale(0.97, 0.31),
		title = "1. Earn Points", lines = {
			g("+1 point") .. " every second, even " .. g("AFK"),
			g("+100 points") .. " per checkpoint & PvP kill",
			"Bonus from " .. g("quests") .. ", daily rewards & spins",
			g("Rebirth") .. " to earn checkpoints again",
		} },
	{ from = "Frame2", name = "HTP152_UGC", pos = UDim2.fromScale(0.0232, 0.365), size = UDim2.fromScale(0.9582, 0.2),
		title = "2. Get Free UGC", lines = {
			"Spend your points in the " .. g("UGC Shop"),
			"Redeem real " .. g("Free UGC") .. " items!",
		} },
	{ from = "Frame3", name = "HTP152_Help", pos = UDim2.fromScale(0.0232, 0.5851), size = UDim2.fromScale(0.9531, 0.1531),
		title = "Need Help?", textWidth = 0.5, lines = {
			"Learn to earn " .. g("faster"),
		} },
}

local function findLabel(frame, prefix)
	for _, d in ipairs(frame:GetChildren()) do
		if d:IsA("TextLabel") and string.sub(d.Text, 1, #prefix) == prefix then return d end
	end
	return nil
end

local function buildCard(inner, spec, titleTpl, lineTpl)
	local old = inner:FindFirstChild(spec.from)
	if not (old and old:IsA("GuiObject")) then return end
	local card = old:Clone()               -- même fond, coin, contour et icône que l'original
	card.Name = spec.name
	for _, c in ipairs(card:GetChildren()) do
		if c:IsA("TextLabel") or c:IsA("LuaSourceContainer") then c:Destroy() end
	end
	card.Position, card.Size, card.Visible = spec.pos, spec.size, true

	local icon = card:FindFirstChildOfClass("ImageLabel")
	if icon then
		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.Position = UDim2.fromScale(0.02, 0.5)
		icon.Size = UDim2.fromScale(0.18, 0.8)
	end

	local box = Instance.new("Frame")
	box.Name = "Text"
	box.BackgroundTransparency = 1
	box.Position = UDim2.fromScale(0.22, 0.06)
	box.Size = UDim2.fromScale(spec.textWidth or 0.76, 0.88)
	box.ZIndex = card.ZIndex
	box.Parent = card
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0.02, 0)
	list.Parent = box

	local n = #spec.lines
	local titleH = (n >= 3) and 0.24 or (n == 2 and 0.36 or 0.5)
	local lineH = (0.96 - titleH - 0.02 * n) / n

	local t = titleTpl:Clone()
	t.Name = "Title"
	t.RichText = false
	t.Text = spec.title
	t.TextColor3 = TITLE_GREEN
	t.TextScaled = true
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Position, t.Size, t.LayoutOrder = UDim2.new(), UDim2.fromScale(1, titleH), 0
	t.Parent = box
	local tc = Instance.new("UITextSizeConstraint"); tc.MaxTextSize = 34; tc.Parent = t

	for i, text in ipairs(spec.lines) do
		local l = lineTpl:Clone()
		l.Name = "Line" .. i
		l.RichText = true
		l.Text = "•  " .. text
		l.TextColor3 = WHITE
		l.TextScaled = true
		l.TextWrapped = true
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.Position, l.Size, l.LayoutOrder = UDim2.new(), UDim2.fromScale(1, lineH), i
		l.Parent = box
		local c = Instance.new("UITextSizeConstraint"); c.MaxTextSize = 24; c.Parent = l
	end

	old.Visible = false
	card.Parent = inner
end

-- ═══════════════════════ 2) BOUTONS AU STYLE DES SETTINGS ═══════════════════════
local clickSound
local function playClick()
	if not clickSound then
		clickSound = Instance.new("Sound")
		clickSound.Name = "HTP152_Click"
		clickSound.SoundId = CLICK_SOUND_ID
		clickSound.Volume = 0.5
		clickSound.Parent = SoundService
	end
	SoundService:PlayLocalSound(clickSound)
end

local function style3D(btn, col)
	if not (btn and btn:IsA("GuiButton")) or btn:FindFirstChild("HTP152_Face") then return end
	local depth, radius = 4, UDim.new(0, 10)
	local label = btn:FindFirstChildOfClass("TextLabel")
	-- l'ancien fond reste là (ses scripts « hover effect »/« scale hover » le pilotent),
	-- mais devient invisible : le nouveau dessus le remplace
	btn.BackgroundTransparency = 1
	btn.AutoButtonColor = false
	local grad = btn:FindFirstChildOfClass("UIGradient"); if grad then grad.Enabled = false end
	local stroke = btn:FindFirstChildOfClass("UIStroke"); if stroke then stroke.Enabled = false end

	local edge = Instance.new("Frame")
	edge.Name = "HTP152_Edge"
	edge.BackgroundColor3 = col[3]
	edge.BorderSizePixel = 0
	edge.Position = UDim2.fromOffset(0, depth)
	edge.Size = UDim2.new(1, 0, 1, -depth)
	edge.ZIndex = btn.ZIndex
	edge.Active = false
	local ec = Instance.new("UICorner"); ec.CornerRadius = radius; ec.Parent = edge
	edge.Parent = btn

	local face = Instance.new("Frame")
	face.Name = "HTP152_Face"
	face.BackgroundColor3 = WHITE
	face.BorderSizePixel = 0
	face.Size = UDim2.new(1, 0, 1, -depth)
	face.ZIndex = btn.ZIndex + 1
	face.Active = false
	local fc = Instance.new("UICorner"); fc.CornerRadius = radius; fc.Parent = face
	local fg = Instance.new("UIGradient"); fg.Rotation = 90; fg.Color = ColorSequence.new(col[1], col[2]); fg.Parent = face
	face.Parent = btn

	if label then
		label.Parent = face
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Position = UDim2.fromScale(0.5, 0.5)
		label.Size = UDim2.fromScale(0.9, 0.8)
		label.TextColor3 = WHITE
		label.ZIndex = btn.ZIndex + 2
		local ls = label:FindFirstChildOfClass("UIStroke")
		if ls then ls.Color = col[3]; ls.Thickness = 1.6; ls.Enabled = true end
	end

	-- enfoncement visible : le dessus descend sur le socle
	local function press(down) face.Position = UDim2.fromOffset(0, down and depth or 0) end
	btn.MouseButton1Down:Connect(function() press(true) end)
	btn.MouseButton1Up:Connect(function() press(false) end)
	btn.MouseLeave:Connect(function() press(false) end)
	btn.Activated:Connect(function()
		playClick()
		task.delay(0.08, function() press(false) end)
	end)
end

-- ═══════════════════════════════ 3) PANNEAUX PUB ═══════════════════════════════
-- Les 2 panneaux sont de VRAIS panneaux posés dans Studio par l'installeur
-- (Workspace ▸ HowToPlayAds152 ▸ AdBoardL / AdBoardR, 9 × 6,2 studs = taille valide Roblox),
-- rangés très loin dans le ciel. Ce script les déplace CHEZ CE JOUEUR SEULEMENT
-- (changement local, rien n'est envoyé au serveur), puis les range à nouveau.
local htp, inner              -- HtpButton2 (la fenêtre) et HtpButton (le panneau)
local placed = false          -- panneaux actuellement à côté de la fenêtre ?
local lastInput = nil         -- jamais touché → pas de pub (protège les arrivées AFK)
local gen = 0                 -- annule les minuteries périmées
local adsAllowed = nil        -- PolicyService (nil = pas encore su)
local noRoomUntil = 0         -- pas la place : on ne recalcule pas à chaque mouvement de souris
local parkCF = {}             -- position de rangement d'origine de chaque panneau

local function adsOn()
	return ADS.Enabled and workspace:GetAttribute("HowToPlayAds") ~= false
end
local function menuOpen()
	return htp ~= nil and htp.Parent ~= nil and htp.Visible and inner ~= nil and inner.Visible
end
local function playerActive()
	return lastInput ~= nil and (os.clock() - lastInput) < ADS.IdleLimit
end
local function cameFromAfkReload()
	return player:GetAttribute("AfkReloadAt") ~= nil
end

local function boards()
	local m = workspace:FindFirstChild("HowToPlayAds152")
	local l = m and m:FindFirstChild("AdBoardL")
	local r = m and m:FindFirstChild("AdBoardR")
	if l and r and l:IsA("BasePart") and r:IsA("BasePart") then return l, r end
	return nil
end

local function clearBoards()
	gen += 1
	if not placed then return end
	placed = false
	local l, r = boards()
	for _, b in ipairs({ l, r }) do
		if b and parkCF[b] then b.CFrame = parkCF[b] end -- retour au rangement
	end
end

local function canShow()
	return adsOn() and adsAllowed == true and menuOpen() and playerActive()
		and not cameFromAfkReload() and boards() ~= nil
end

local scheduleIdleCheck -- (déclaré plus bas)

local function placeBoards()
	if placed or os.clock() < noRoomUntil or not canShow() then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	local l, r = boards()
	local vp = cam.ViewportSize
	local left, right = htp.AbsolutePosition.X, htp.AbsolutePosition.X + htp.AbsoluteSize.X
	local midY = (vp.Y - 36) * ADS.CenterY  -- (coordonnées d'interface)
	local camCF = cam.CFrame
	local pxToStud = 2 * math.tan(math.rad(cam.FieldOfView) / 2) / vp.Y -- studs par pixel, à 1 stud

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character, workspace:FindFirstChild("HowToPlayAds152") }

	local count = 0
	for i, gap in ipairs({ { 0, left }, { right, vp.X } }) do
		local b = (i == 1) and l or r
		parkCF[b] = parkCF[b] or b.CFrame
		local wPx = math.min((gap[2] - gap[1]) * 0.82, vp.Y * ADS.MaxHeight * ADS.Ratio)
		-- règle Roblox : au moins 1,5 % de l'écran (on vise bien plus : ADS.MinScreenShare)
		local share = (wPx * wPx / ADS.Ratio) / (vp.X * vp.Y)
		if wPx >= ADS.MinWidthPx and share >= ADS.MinScreenShare then
			-- le panneau garde sa taille Studio (valide) : on choisit la DISTANCE pour qu'il remplisse le trou
			local dist = b.Size.X / (wPx * pxToStud)
			local cx = (gap[1] + gap[2]) / 2
			local ray = cam:ScreenPointToRay(cx, midY)
			local pos = ray.Origin + ray.Direction * dist
			-- règle Roblox : rien ne doit cacher la pub → centre + 2 coins vérifiés jusqu'au panneau
			local free = dist >= ADS.MinDistance and dist <= ADS.MaxDistance
			if free then
				local hw, hh = wPx * 0.45, wPx / ADS.Ratio * 0.45
				for _, pt in ipairs({ { cx, midY }, { cx - hw, midY - hh }, { cx + hw, midY + hh } }) do
					local rr = cam:ScreenPointToRay(pt[1], pt[2])
					if workspace:Raycast(rr.Origin, rr.Direction * (dist + 1), params) then free = false; break end
				end
			end
			if free then
				-- face avant tournée vers la caméra, droite à l'écran ; posé UNE fois (ne suit pas la caméra)
				b.CFrame = CFrame.lookAt(pos, camCF.Position, camCF.UpVector)
				count += 1
			end
		end
	end
	if count == 0 then noRoomUntil = os.clock() + 5; return end
	placed = true
	scheduleIdleCheck()
end

-- minuterie unique (relancée, pas de boucle) : range les panneaux après 60 s sans rien toucher
function scheduleIdleCheck()
	gen += 1
	local my = gen
	local left = ADS.IdleLimit - (os.clock() - (lastInput or 0))
	task.delay(math.max(0.5, left), function()
		if my ~= gen or not placed then return end
		if playerActive() and menuOpen() and not cameFromAfkReload() and adsOn() then
			scheduleIdleCheck()
		else
			clearBoards()
		end
	end)
end

local function onMenuChanged()
	if not menuOpen() then clearBoards(); return end
	local my = gen
	task.delay(ADS.OpenDelay, function()
		if my == gen and menuOpen() then placeBoards() end
	end)
end

local function onInput()
	lastInput = os.clock()
	-- le joueur revient après une pause, fenêtre toujours ouverte : on remet les panneaux
	if not placed and menuOpen() and canShow() then placeBoards() end
end

-- ═══════════════════════════════ DÉMARRAGE ═══════════════════════════════
local function setup()
	local gui = playerGui:WaitForChild("How to Play", 60)
	htp = gui and gui:WaitForChild("HtpButton2", 30)
	inner = htp and htp:WaitForChild("HtpButton", 30)
	if not inner then return end
	if inner:FindFirstChild("HTP152_Earn") then return end -- déjà fait (script relancé)

	-- modèles de texte : on recopie le style exact des anciens textes (police, contour)
	local f1 = inner:WaitForChild("Frame", 10)
	local titleTpl = f1 and findLabel(f1, "1. Earn")
	local lineTpl = f1 and findLabel(f1, "• Earn")
	if titleTpl and lineTpl then
		for _, spec in ipairs(CARDS) do buildCard(inner, spec, titleTpl, lineTpl) end
		local sf = inner:FindFirstChild("ScrollingFrame")
		if sf and sf:IsA("GuiObject") and #sf:GetChildren() == 0 then sf.Visible = false end
	else
		warn("[HowToPlay152] textes d'origine introuvables : cartes laissées comme avant")
	end

	style3D(inner:FindFirstChild("ShopToggle"), COL.green)
	style3D(inner:FindFirstChild("TUTORIAL"), COL.orange)

	-- 📺 panneaux pub
	htp:GetPropertyChangedSignal("Visible"):Connect(onMenuChanged)
	inner:GetPropertyChangedSignal("Visible"):Connect(onMenuChanged)
	task.spawn(function() -- modèle « Persistent » : il arrive tout seul au join, même avec le streaming
		if not workspace:WaitForChild("HowToPlayAds152", 60) then
			warn("[HowToPlay152] Workspace ▸ HowToPlayAds152 introuvable : pas de panneaux pub")
		end
	end)
	player:GetAttributeChangedSignal("AfkReloadAt"):Connect(function()
		if cameFromAfkReload() then clearBoards() end
	end)
	workspace:GetAttributeChangedSignal("HowToPlayAds"):Connect(function()
		if not adsOn() then clearBoards() else onMenuChanged() end
	end)
	onMenuChanged()
end

UserInputService.InputBegan:Connect(onInput)
UserInputService.InputChanged:Connect(function(input)
	local t = input.UserInputType
	if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch
		or t == Enum.UserInputType.MouseWheel or t == Enum.UserInputType.Gamepad1 then
		onInput()
	end
end)

-- Roblox décide qui peut voir des pubs (âge, pays…) : sinon, aucun panneau
task.spawn(function()
	local ok, info = pcall(function()
		return game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(player)
	end)
	adsAllowed = ok and type(info) == "table" and info.AreAdsAllowed ~= false
	if adsAllowed then onMenuChanged() end
end)

task.spawn(setup)
