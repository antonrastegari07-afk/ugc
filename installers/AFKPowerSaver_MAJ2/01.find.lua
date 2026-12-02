--════════════════════════════════════════════════════════════════════════════
-- 💤 AFK POWER SAVER — économie de batterie quand le joueur est AFK   [AFKSave v1]
--    📍 LocalScript dans StarterPlayer ▸ StarterPlayerScripts (créé par l'installeur)
--    Pour le retirer : require(...AFKPowerSaver)("uninstall") — ou supprime ce script.
--
--  100 % CÔTÉ CLIENT : rien n'est envoyé au serveur, rien n'est sauvegardé,
--  aucun réglage du joueur n'est modifié (tout est remis EXACTEMENT comme avant).
--
--  • Étape 1 (après 60 s sans rien toucher) : ombres + effets de lumière coupés.
--  • Étape 2 (après 120 s) : le monde 3D n'est plus dessiné du tout (le plus gros gain
--    de batterie) et un écran AFK s'affiche : points qui montent en direct, gain depuis
--    le début de l'AFK, multiplicateur, progression vers la prochaine UGC, temps AFK.
--  • Le premier toucher / mouvement / touche remet tout comme avant, instantanément.
--  • Jamais en arène, jamais si le perso est mort. Le rechargement AFK (14 min) marche pareil.
--════════════════════════════════════════════════════════════════════════════
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")
local TweenService     = game:GetService("TweenService")
local RS               = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

-- ⚙️ RÉGLAGES
local CONFIG = {
	STEP1_AFTER   = 60,     -- s d'inactivité → ombres / effets coupés
	STEP2_AFTER   = 120,    -- s d'inactivité → rendu 3D coupé + écran AFK
	MOBILE_ONLY   = true,   -- true = seulement téléphones / tablettes (false = aussi PC)
}
local IS_TOUCH = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
if CONFIG.MOBILE_ONLY and not IS_TOUCH then return end
-- coupure en direct sans republier : workspace:SetAttribute("AFKPowerSaver", false)

local UGC_PRICES = {}
pcall(function()
	local cfg = require(RS:WaitForChild("UGC_CONFIG", 10))
	for _, it in ipairs(cfg.Items or {}) do
		if tonumber(it.Price) then table.insert(UGC_PRICES, tonumber(it.Price)) end
	end
	table.sort(UGC_PRICES)
end)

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
local gui, refs = nil, nil
local function fmt(n)
	n = tonumber(n) or 0
	if n >= 1e9 then return string.format("%.2fB", n / 1e9) end
	if n >= 1e6 then return string.format("%.2fM", n / 1e6) end
	if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
	return tostring(math.floor(n))
end
local function dur(s)
	s = math.max(0, math.floor(s))
	local h, m = math.floor(s / 3600), math.floor((s % 3600) / 60)
	if h > 0 then return string.format("%dh %02dmin", h, m) end
	return string.format("%dmin %02ds", m, s % 60)
end
local function points()
	local ls = player:FindFirstChild("leaderstats")
	local p = ls and ls:FindFirstChild("Points")
	return p and tonumber(p.Value) or tonumber(player:GetAttribute("Points")) or 0
end

local function txt(parent, props)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextColor3 = props.color or Color3.new(1, 1, 1)
	l.TextScaled = true
	l.Text = props.text or ""
	l.Size = props.size
	l.Position = props.pos
	l.AnchorPoint = props.anchor or Vector2.new(0.5, 0.5)
	l.TextTransparency = props.alpha or 0
	l.Parent = parent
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
	-- halos qui dérivent lentement (2 tweens, quasi gratuit)
	for i, col in ipairs({ Color3.fromRGB(120, 80, 255), Color3.fromRGB(40, 200, 170) }) do
		local o = Instance.new("Frame")
		o.Size = UDim2.fromScale(0.7, 0.7)
		o.SizeConstraint = Enum.SizeConstraint.RelativeYY
		o.AnchorPoint = Vector2.new(0.5, 0.5)
		o.Position = UDim2.fromScale(i == 1 and 0.2 or 0.8, i == 1 and 0.25 or 0.75)
		o.BackgroundColor3 = col
		o.BackgroundTransparency = 0.85
		o.BorderSizePixel = 0
		o.Parent = bg
		local c = Instance.new("UICorner") ; c.CornerRadius = UDim.new(1, 0) ; c.Parent = o
		TweenService:Create(o, TweenInfo.new(14 + i * 3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Position = UDim2.fromScale(i == 1 and 0.75 or 0.25, i == 1 and 0.7 or 0.3) }):Play()
	end
	-- ton avatar (image servie par Roblox, aucun rendu 3D)
	local av = Instance.new("ImageLabel")
	av.BackgroundTransparency = 1
	av.Image = "rbxthumb://type=AvatarBust&id=" .. player.UserId .. "&w=420&h=420"
	av.Size = UDim2.fromScale(0.34, 0.34)
	av.SizeConstraint = Enum.SizeConstraint.RelativeYY
	av.AnchorPoint = Vector2.new(0.5, 0.5)
	av.Position = UDim2.fromScale(0.5, 0.24)
	av.Parent = bg
	TweenService:Create(av, TweenInfo.new(2.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Position = UDim2.fromScale(0.5, 0.215) }):Play()
	txt(bg, { text = "💤 AFK MODE", size = UDim2.fromScale(0.6, 0.05), pos = UDim2.fromScale(0.5, 0.44),
		color = Color3.fromRGB(190, 170, 255) })
	local r = {}
	r.points = txt(bg, { text = "", size = UDim2.fromScale(0.8, 0.09), pos = UDim2.fromScale(0.5, 0.53) })
	r.gain = txt(bg, { text = "", size = UDim2.fromScale(0.8, 0.045), pos = UDim2.fromScale(0.5, 0.605),
		color = Color3.fromRGB(110, 235, 150) })
	r.rate = txt(bg, { text = "", size = UDim2.fromScale(0.8, 0.035), pos = UDim2.fromScale(0.5, 0.65),
		color = Color3.fromRGB(255, 215, 90) })
	-- barre vers la prochaine UGC
	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromScale(0.62, 0.028)
	bar.AnchorPoint = Vector2.new(0.5, 0.5)
	bar.Position = UDim2.fromScale(0.5, 0.72)
	bar.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
	bar.BorderSizePixel = 0
	bar.Parent = bg
	local bc = Instance.new("UICorner") ; bc.CornerRadius = UDim.new(1, 0) ; bc.Parent = bar
	r.fill = Instance.new("Frame")
	r.fill.Size = UDim2.fromScale(0, 1)
	r.fill.BackgroundColor3 = Color3.fromRGB(255, 150, 220)
	r.fill.BorderSizePixel = 0
	r.fill.Parent = bar
	local fc = Instance.new("UICorner") ; fc.CornerRadius = UDim.new(1, 0) ; fc.Parent = r.fill
	r.ugc = txt(bg, { text = "", size = UDim2.fromScale(0.8, 0.032), pos = UDim2.fromScale(0.5, 0.765),
		color = Color3.fromRGB(230, 230, 240) })
	r.time = txt(bg, { text = "", size = UDim2.fromScale(0.8, 0.03), pos = UDim2.fromScale(0.5, 0.82),
		color = Color3.fromRGB(160, 160, 185) })
	r.hint = txt(bg, { text = "Touch the screen to come back", size = UDim2.fromScale(0.7, 0.032),
		pos = UDim2.fromScale(0.5, 0.92), color = Color3.fromRGB(200, 200, 220) })
	TweenService:Create(r.hint, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ TextTransparency = 0.6 }):Play()
	g.Parent = player:WaitForChild("PlayerGui")
	return g, r
end

local afkStart, afkStartPts = 0, 0
local function refresh()
	if not refs then return end
	local p = points()
	local mult = tonumber(player:GetAttribute("PointsMultiplier")) or 1
	refs.points.Text = "💎 " .. fmt(p)
	refs.gain.Text = "+" .. fmt(math.max(0, p - afkStartPts)) .. " since you went AFK"
	refs.rate.Text = string.format("⚡ x%s  ·  +%s / min", (mult % 1 == 0) and tostring(mult) or string.format("%.2f", mult), fmt(mult * 60))
	local target
	for _, price in ipairs(UGC_PRICES) do if price > p then target = price break end end
	if target then
		refs.fill.Size = UDim2.fromScale(math.clamp(p / target, 0, 1), 1)
		local left = (target - p) / math.max(mult, 0.01)
		refs.ugc.Text = string.format("Next UGC: %s / %s  ·  ~%s", fmt(p), fmt(target), dur(left))
	else
		refs.fill.Size = UDim2.fromScale(1, 1)
		refs.ugc.Text = "🎽 You can claim a UGC right now!"
	end
	refs.time.Text = "AFK for " .. dur(os.clock() - afkStart)
end

local function canSleep()
	if workspace:GetAttribute("AFKPowerSaver") == false then return false end
	if player:GetAttribute("InArena") == true then return false end
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end
	return true
end

local function enterStage2()
	stage = 2
	afkStart, afkStartPts = os.clock() - CONFIG.STEP2_AFTER, points()
	gui, refs = buildScreen()
	refresh()
	pcall(function() RunService:Set3dRenderingEnabled(false) end)
end

wake = function()
	if stage == 0 then return end
	stage = 0
	pcall(function() RunService:Set3dRenderingEnabled(true) end)
	lightOn()
	if gui then gui:Destroy() end
	gui, refs = nil, nil
end

-- boucle légère : 1 vérification par seconde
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
			refresh()
		end
	end
end)

-- sécurité : si le script est retiré / le joueur part, tout est remis comme avant
script.Destroying:Connect(wake)
