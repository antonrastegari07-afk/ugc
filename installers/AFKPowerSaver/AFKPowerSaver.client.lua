--════════════════════════════════════════════════════════════════════════════
-- 💤 AFK POWER SAVER — économie de batterie quand le joueur est AFK   [AFKSave v3]
--    📍 LocalScript dans StarterPlayer ▸ StarterPlayerScripts (créé par l'installeur)
--
--  100 % CÔTÉ CLIENT : rien n'est envoyé au serveur, rien n'est sauvegardé,
--  aucun réglage du joueur n'est modifié (tout est remis EXACTEMENT comme avant).
--
--  • 60 s sans rien toucher  : ombres + effets de lumière coupés
--  • 120 s sans rien toucher : le monde 3D n'est plus dessiné (gros gain de batterie)
--    → écran AFK : « AFK MODE », ton perso, tes points (comme sur ton billboard,
--      mis à jour en direct) et chaque seconde une pièce « +X » qui saute et rentre
--      dans le nombre.
--  • Rechargement AFK (téléport vers un nouveau serveur) : l'écran AFK revient TOUT DE SUITE.
--  • Le premier toucher / mouvement / touche remet tout comme avant.
--  • Jamais en arène, jamais si le perso est mort.
--  Coupure en direct sans republier : workspace:SetAttribute("AFKPowerSaver", false)
--════════════════════════════════════════════════════════════════════════════
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")
local TweenService     = game:GetService("TweenService")
local TeleportService  = game:GetService("TeleportService")

local player = Players.LocalPlayer

-- ⚙️ RÉGLAGES
local CONFIG = {
	STEP1_AFTER  = 60,      -- s d'inactivité → ombres / effets coupés
	STEP2_AFTER  = 120,     -- s d'inactivité → rendu 3D coupé + écran AFK
	MOBILE_ONLY  = true,    -- true = seulement téléphones / tablettes (false = aussi PC)
	COIN_ICON    = "rbxassetid://109902708234199",   -- ta pièce du billboard de points
	POP_COIN     = "rbxassetid://100954340388528",   -- ta pièce de l'effet « coins »
	GOLD         = Color3.fromRGB(255, 214, 74),
	RESUME_WINDOW = 1200,   -- s : après un rechargement AFK, on revient direct en mode AFK
	SEP          = ",",     -- séparateur des milliers : 1,775,264 (mets "." pour 1.775.264)
	COIN_HOLD    = 2.6,     -- s : une pièce « +X » reste visible avant de rentrer dans le nombre
}
local IS_TOUCH = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
if CONFIG.MOBILE_ONLY and not IS_TOUCH then return end

-- 1,775,264 (séparateur réglable dans CONFIG.SEP)
local function formatPoints(n)
	n = math.floor(tonumber(n) or 0)
	local neg = n < 0
	local s = tostring(math.abs(n)):reverse():gsub("(%d%d%d)", "%1" .. CONFIG.SEP):reverse()
	if s:sub(1, #CONFIG.SEP) == CONFIG.SEP then s = s:sub(#CONFIG.SEP + 1) end
	return (neg and "-" or "") .. s
end
local function points()
	return tonumber(player:GetAttribute("Points")) or 0
end

-- ── inactivité ───────────────────────────────────────────────────────────
local lastInput = os.clock()
local stage = 0          -- 0 normal · 1 léger · 2 écran AFK
local wake               -- forward
local function active()
	lastInput = os.clock()
	if stage > 0 then wake() end
end
UserInputService.InputBegan:Connect(active)
UserInputService.InputChanged:Connect(function(input)
	local t = input.UserInputType
	if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.MouseWheel
		or t == Enum.UserInputType.Touch or t.Name:find("Gamepad") then
		active()
	end
end)
UserInputService.TouchStarted:Connect(active)

-- mémoire « j'étais AFK » qui survit au téléport (rechargement AFK)
local function rememberAfk(on)
	pcall(function() TeleportService:SetTeleportSetting("AFKPowerSaverAt", on and os.time() or 0) end)
end

-- ── étape 1 : lumière (valeurs d'origine gardées, remises à l'identique) ───
local saved = nil
local function lightOff()
	if saved then return end
	saved = { shadows = Lighting.GlobalShadows, fx = {} }
	pcall(function() Lighting.GlobalShadows = false end)
	for _, e in ipairs(Lighting:GetChildren()) do
		if e:IsA("PostEffect") and e.Enabled then
			saved.fx[e] = true
			e.Enabled = false
		end
	end
end
local function lightOn()
	if not saved then return end
	pcall(function() Lighting.GlobalShadows = saved.shadows end)
	for e in pairs(saved.fx) do
		if e.Parent then e.Enabled = true end
	end
	saved = nil
end

-- ── étape 2 : écran AFK ───────────────────────────────────────────────────
local gui, numLabel, numScale, numBox, conns = nil, nil, nil, nil, {}
local hiddenGuis = {}

local function outline(inst, thick)
	local s = Instance.new("UIStroke")
	s.Color = Color3.new(0, 0, 0)
	s.Thickness = thick or 3
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = inst
	return s
end
local function txt(parent, text, size, pos, color)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextColor3 = color or Color3.new(1, 1, 1)
	l.TextScaled = true
	l.Text = text
	l.Size = size
	l.Position = pos
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Parent = parent
	outline(l, 3)
	return l
end

local function buildScreen()
	local g = Instance.new("ScreenGui")
	g.Name = "AFKPowerSaverScreen"
	g.IgnoreGuiInset = true
	g.ResetOnSpawn = false
	g.DisplayOrder = 2000
	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(10, 12, 22)
	bg.BorderSizePixel = 0
	bg.Parent = g
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(Color3.fromRGB(26, 20, 52), Color3.fromRGB(8, 30, 40))
	grad.Rotation = 35
	grad.Parent = bg

	txt(bg, "AFK MODE", UDim2.fromScale(0.7, 0.085), UDim2.fromScale(0.5, 0.1))

	-- ton perso (image servie par Roblox, aucun rendu 3D)
	local av = Instance.new("ImageLabel")
	av.BackgroundTransparency = 1
	av.Image = "rbxthumb://type=AvatarBust&id=" .. player.UserId .. "&w=420&h=420"
	av.Size = UDim2.fromScale(0.32, 0.32)
	av.SizeConstraint = Enum.SizeConstraint.RelativeYY
	av.AnchorPoint = Vector2.new(0.5, 0.5)
	av.Position = UDim2.fromScale(0.5, 0.33)
	av.Parent = bg
	TweenService:Create(av, TweenInfo.new(2.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Position = UDim2.fromScale(0.5, 0.31) }):Play()

	-- 🪙 tes points, au milieu
	local box = Instance.new("Frame")
	box.BackgroundTransparency = 1
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.6)
	box.Size = UDim2.fromScale(0.9, 0.12)
	box.Parent = bg
	local sc = Instance.new("UIScale") ; sc.Parent = box
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.HorizontalAlignment = Enum.HorizontalAlignment.Center
	row.VerticalAlignment = Enum.VerticalAlignment.Center
	row.Padding = UDim.new(0.015, 0)
	row.Parent = box
	local coin = Instance.new("ImageLabel")
	coin.BackgroundTransparency = 1
	coin.Image = CONFIG.COIN_ICON
	coin.Size = UDim2.fromScale(1, 1)
	coin.SizeConstraint = Enum.SizeConstraint.RelativeYY
	coin.LayoutOrder = 1
	coin.Parent = box
	local n = Instance.new("TextLabel")
	n.BackgroundTransparency = 1
	n.Font = Enum.Font.FredokaOne
	n.TextColor3 = Color3.new(1, 1, 1)
	local vpY = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.Y or 600
	n.TextSize = math.clamp(math.floor(vpY * 0.1), 28, 100)   -- taille fixe : le nombre garde sa place à côté de la pièce
	n.AutomaticSize = Enum.AutomaticSize.X
	n.Size = UDim2.fromScale(0, 1)
	n.LayoutOrder = 2
	n.Text = formatPoints(points())
	n.Parent = box
	outline(n, 4)

	local hint = txt(bg, "Touch the screen to come back", UDim2.fromScale(0.9, 0.07), UDim2.fromScale(0.5, 0.88),
		Color3.fromRGB(230, 230, 245))
	-- clignote lentement (comme avant)
	local blink = TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	TweenService:Create(hint, blink, { TextTransparency = 0.6 }):Play()
	local hstroke = hint:FindFirstChildOfClass("UIStroke")
	if hstroke then TweenService:Create(hstroke, blink, { Transparency = 0.6 }):Play() end

	g.Parent = player:WaitForChild("PlayerGui")
	return g, n, sc, box
end

local function pulse()
	if not numScale then return end
	numScale.Scale = 1.12
	TweenService:Create(numScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

-- 🪙 une pièce « +X » qui saute, reste un moment (plusieurs à la fois), puis rentre dans le nombre
-- places autour du nombre (jamais 2 pièces au même endroit)
local SLOTS = {
	Vector2.new(0.20, 0.50), Vector2.new(0.80, 0.50), Vector2.new(0.17, 0.70), Vector2.new(0.83, 0.70),
	Vector2.new(0.33, 0.76), Vector2.new(0.67, 0.76), Vector2.new(0.30, 0.46), Vector2.new(0.70, 0.46),
}
local slotBusy = {}
local function takeSlot()
	local free = {}
	for i = 1, #SLOTS do if not slotBusy[i] then table.insert(free, i) end end
	if #free == 0 then return nil end
	local i = free[math.random(1, #free)]
	slotBusy[i] = true
	return i
end
local function popCoin(amount)
	if not gui or not numBox then return end
	local root = gui:FindFirstChildOfClass("Frame")
	if not root then return end
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
	local unit = math.clamp(vp.Y / 900, 0.6, 1.6)
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Size = UDim2.fromOffset(160 * unit, 56 * unit)
	local slot = takeSlot()
	if not slot then holder:Destroy() ; pulse() ; return end   -- trop de pièces à l'écran : le nombre bouge quand même
	local sp = SLOTS[slot]
	local side = sp.X < 0.5 and -1 or 1
	local x, y = sp.X + (math.random() - 0.5) * 0.04, sp.Y + (math.random() - 0.5) * 0.03
	holder.Position = UDim2.fromScale(x, y)
	holder.ZIndex = 20
	holder.Parent = root
	local s = Instance.new("UIScale") ; s.Scale = 0 ; s.Parent = holder
	local c = Instance.new("ImageLabel")
	c.BackgroundTransparency = 1
	c.Image = CONFIG.POP_COIN
	c.Size = UDim2.fromScale(1, 1)
	c.SizeConstraint = Enum.SizeConstraint.RelativeYY
	c.ZIndex = 21
	c.Parent = holder
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextColor3 = CONFIG.GOLD
	t.Text = "+" .. formatPoints(amount)
	t.Position = UDim2.new(0, 60 * unit, 0, 0)
	t.Size = UDim2.new(1, -60 * unit, 1, 0)
	t.ZIndex = 21
	t.Parent = holder
	local ts = outline(t, 3)
	-- 1) pop cartoon
	TweenService:Create(s, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	TweenService:Create(c, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = side * 15 }):Play()
	-- petit flottement pendant l'attente
	TweenService:Create(holder, TweenInfo.new(CONFIG.COIN_HOLD, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ Position = UDim2.fromScale(x, y - 0.025) }):Play()
	task.delay(CONFIG.COIN_HOLD, function()
		slotBusy[slot] = nil
		if not holder.Parent then return end
		-- 2) aspirée dans le nombre
		local tw = TweenService:Create(holder, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = numBox.Position })
		TweenService:Create(s, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.3 }):Play()
		TweenService:Create(t, TweenInfo.new(0.32), { TextTransparency = 1 }):Play()
		TweenService:Create(ts, TweenInfo.new(0.32), { Transparency = 1 }):Play()
		tw:Play()
		tw.Completed:Connect(function()
			holder:Destroy()
			pulse()
		end)
	end)
end

local function canSleep()
	if workspace:GetAttribute("AFKPowerSaver") == false then return false end
	if player:GetAttribute("InArena") == true then return false end
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end
	return true
end

local lastTick = 0
local function enterStage2()
	stage = 2
	gui, numLabel, numScale, numBox = buildScreen()
	lastTick = points()
	-- le nombre suit l'attribut Points en direct, exactement comme le billboard
	table.insert(conns, player:GetAttributeChangedSignal("Points"):Connect(function()
		if numLabel then numLabel.Text = formatPoints(points()) end
	end))
	-- l'effet « coins » du jeu vise le billboard 3D (invisible ici) : caché le temps de l'AFK
	local pg = player:FindFirstChildOfClass("PlayerGui")
	local fx = pg and pg:FindFirstChild("CoinRewardGui")
	if fx and fx:IsA("ScreenGui") and fx.Enabled then fx.Enabled = false ; hiddenGuis[fx] = true end
	rememberAfk(true)
	pcall(function() RunService:Set3dRenderingEnabled(false) end)
end

wake = function()
	if stage == 0 then return end
	stage = 0
	pcall(function() RunService:Set3dRenderingEnabled(true) end)
	lightOn()
	for _, c in ipairs(conns) do c:Disconnect() end
	conns = {}
	for g in pairs(hiddenGuis) do if g.Parent then g.Enabled = true end end
	hiddenGuis = {}
	if gui then gui:Destroy() end
	gui, numLabel, numScale, numBox = nil, nil, nil, nil
	rememberAfk(false)
end

-- 💤 arrivée après un rechargement AFK → on revient direct en mode AFK
task.spawn(function()
	local ok, at = pcall(function() return TeleportService:GetTeleportSetting("AFKPowerSaverAt") end)
	at = ok and tonumber(at) or 0
	if at <= 0 or os.time() - at > CONFIG.RESUME_WINDOW then return end
	local t0 = os.clock()
	while os.clock() - t0 < 60 and (player:GetAttribute("Points") == nil or not canSleep()) do task.wait(0.5) end
	if stage == 0 and os.clock() - lastInput >= os.clock() - t0 - 0.5 and canSleep() then
		lightOff()
		enterStage2()
	end
end)

-- boucle légère : 1 vérification par seconde (+ la pièce « +X » de la seconde)
task.spawn(function()
	while true do
		task.wait(1)
		local idle = os.clock() - lastInput
		if stage > 0 and not canSleep() then
			wake()
			lastInput = os.clock()
		elseif stage == 0 and idle >= CONFIG.STEP1_AFTER and canSleep() then
			stage = 1
			lightOff()
		elseif stage == 1 and idle >= CONFIG.STEP2_AFTER and canSleep() then
			enterStage2()
		elseif stage == 2 then
			local p = points()
			local gain = p - lastTick
			lastTick = p
			if gain > 0 then popCoin(gain) end
			if math.random(1, 60) == 1 then rememberAfk(true) end   -- rafraîchit la mémoire anti-rechargement
		end
	end
end)

-- sécurité : si le script est retiré, tout est remis comme avant
script.Destroying:Connect(wake)
