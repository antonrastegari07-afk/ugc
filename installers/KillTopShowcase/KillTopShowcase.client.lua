-- 🏆 KillTopShowcase — présentoir du Mk47 Mutant devant chaque classement des KILLS   [KillTopShowcase v1]
--
-- 100 % LOCAL (aucun réseau, aucune modification du serveur, aucun point gagné ou perdu) :
--   • devant chaque panneau « KillLeaderboard1 / KillLeaderboard2 » d'une map chargée, le Mk47 flotte,
--     incliné en diagonale vers le haut, tourne sur lui-même, avec des particules qui sortent du sol ;
--   • un ProximityPrompt « How to unlock » ouvre une petite fenêtre (style Settings) qui explique
--     comment débloquer l'arme (top 100 du classement des kills) + la streak, en petit en dessous.
-- Le modèle d'affichage vient de ReplicatedStorage ▸ KillTopShowcase (fabriqué par l'installeur).
-- Quand la map disparaît, le présentoir disparaît avec elle (il est rangé DANS le modèle du panneau).

local Players      = game:GetService("Players")
local RS           = game:GetService("ReplicatedStorage")
local RunService   = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace    = game:GetService("Workspace")

local LP = Players.LocalPlayer

-- ═══ RÉGLAGES ═══
local CFG = {
	BoardNames  = { KillLeaderboard1 = true, KillLeaderboard2 = true },  -- noms des panneaux des kills
	GunName     = "Mk47 mutant",       -- modèle dans ReplicatedStorage ▸ KillTopShowcase
	Title       = "MK47 MUTANT",
	TopSize     = 100,                 -- doit suivre topSize du board « Kills » (Leaderboards unifed)
	-- placement (pour un panneau de 13 studs de large ; tout suit la taille du panneau)
	Front       = 6,                   -- distance devant le panneau (studs)
	Height      = 3.4,                 -- hauteur du centre de l'arme au-dessus du sol
	Length      = 5.2,                 -- longueur de l'arme affichée
	Tilt        = 28,                  -- inclinaison vers le haut (degrés)
	SpinSpeed   = 45,                  -- rotation (degrés par seconde)
	FloatAmp    = 0.35,                -- flottement haut / bas (studs)
	FloatSpeed  = 1.6,
	AnimDist    = 160,                 -- au-delà, l'arme ne bouge plus et les particules s'arrêtent (économie)
	Gold        = Color3.fromRGB(255, 200, 70),
}

local SRC = RS:WaitForChild("KillTopShowcase", 30)
local GUN = SRC and SRC:WaitForChild(CFG.GunName, 10)
if not GUN then
	warn("[KillTopShowcase] modèle d'affichage introuvable (ReplicatedStorage ▸ KillTopShowcase ▸ " .. CFG.GunName .. ")")
	return
end

-- ════════════════════════════════════════════════════════════════════
-- 🪟 LA FENÊTRE (même recette que les Settings / la Streak)
-- ════════════════════════════════════════════════════════════════════
local ui = nil

local function corner(o, r)
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = o
	return c
end
local function label(parent, props)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.ZIndex = 34
	for k, v in pairs(props) do l[k] = v end
	l.Parent = parent
	return l
end
local function card(parent, props)
	local fr = Instance.new("Frame")
	fr.BackgroundColor3 = Color3.new(1, 1, 1)
	fr.BackgroundTransparency = 0.94
	fr.BorderSizePixel = 0
	fr.ZIndex = 31
	for k, v in pairs(props) do fr[k] = v end
	fr.Parent = parent
	corner(fr, 10)
	return fr
end
-- petit titre de section souligné
local function section(parent, text, y, x, w)
	local t = label(parent, { Text = text, TextSize = 15, TextColor3 = Color3.fromRGB(255, 195, 90),
		Position = UDim2.fromOffset(x, y), Size = UDim2.new(0, w, 0, 20), TextYAlignment = Enum.TextYAlignment.Bottom })
	local line = Instance.new("Frame")
	line.AnchorPoint = Vector2.new(0, 1)
	line.Position = UDim2.new(0, 0, 1, 4)
	line.Size = UDim2.new(1, 0, 0, 1)
	line.BackgroundColor3 = Color3.new(1, 1, 1)
	line.BackgroundTransparency = 0.85
	line.BorderSizePixel = 0
	line.ZIndex = 34
	line.Parent = t
	return t
end
-- bouton 3D (socle sombre + face qui s'enfonce)
local function make3D(btn, edgeColor, topC, botC, radius)
	local DEPTH = 4
	local slot = Instance.new("Frame")
	slot.BackgroundTransparency = 1
	slot.ZIndex = 32
	slot.Parent = btn.Parent
	local edge = Instance.new("Frame")
	edge.Size = UDim2.new(1, 0, 1, -DEPTH)
	edge.Position = UDim2.fromOffset(0, DEPTH)
	edge.BackgroundColor3 = edgeColor
	edge.BorderSizePixel = 0
	edge.ZIndex = 32
	edge.Parent = slot
	corner(edge, radius)
	btn.Size = UDim2.new(1, 0, 1, -DEPTH)
	btn.Position = UDim2.fromOffset(0, 0)
	btn.ZIndex = 33
	btn.Parent = slot
	corner(btn, radius)
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = ColorSequence.new(topC, botC)
	g.Parent = btn
	local function press(down) btn.Position = UDim2.fromOffset(0, down and DEPTH or 0) end
	btn.MouseButton1Down:Connect(function() press(true) end)
	btn.MouseButton1Up:Connect(function() press(false) end)
	btn.MouseLeave:Connect(function() press(false) end)
	btn.Activated:Connect(function() task.delay(0.08, function() press(false) end) end)
	return slot
end

-- armes permanentes de la streak (lues dans StreakRewardsConfig : suivent tes changements)
local function streakGuns()
	local out = {}
	local m = RS:FindFirstChild("StreakRewardsConfig")
	local ok, C = pcall(function() return m and require(m) end)
	if ok and type(C) == "table" and type(C.Rewards) == "table" then
		for day, r in pairs(C.Rewards) do
			if type(day) == "number" and type(r) == "table" and r.type == "perm" and r.kind == "gun" then
				local name = tostring(r.label or r.toolName or "?"):gsub("%s*%(Permanent%)", "")
				table.insert(out, { day = day, name = name })
			end
		end
	end
	table.sort(out, function(a, b) return a.day < b.day end)
	return out
end

local function myKills()
	local ls = LP:FindFirstChild("leaderstats")
	local k = ls and ls:FindFirstChild("Kills")
	if k and (k:IsA("IntValue") or k:IsA("NumberValue")) then return k.Value end
	return tonumber(LP:GetAttribute("TotalKills") or LP:GetAttribute("Kills")) or 0
end

local lastBoard, lastBoardAt = nil, -math.huge
local function fetchBoard()
	if lastBoard and os.clock() - lastBoardAt < 30 then return lastBoard end
	local f = RS:FindFirstChild("GetKillLeaderboard")
	if not (f and f:IsA("RemoteFunction")) then return nil end
	local ok, data = pcall(function() return f:InvokeServer() end)
	if ok and type(data) == "table" then
		lastBoard, lastBoardAt = data, os.clock()
		return data
	end
	return nil
end

local function buildUI()
	local PW, PH = 470, 352
	local gui = Instance.new("ScreenGui")
	gui.Name = "KillTopShowcaseUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 15
	gui.Enabled = false
	gui.Parent = LP:WaitForChild("PlayerGui")

	local overlay = Instance.new("TextButton")
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundColor3 = Color3.new(0, 0, 0)
	overlay.BackgroundTransparency = 0.5
	overlay.Text = ""
	overlay.AutoButtonColor = false
	overlay.ZIndex = 20
	overlay.Parent = gui

	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromOffset(PW, PH)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.BackgroundColor3 = Color3.fromRGB(9, 11, 16)
	panel.BackgroundTransparency = 0   -- opaque (avant 0.3)
	panel.Active = true
	panel.ZIndex = 30
	panel.Parent = gui
	corner(panel, 12)
	local scale = Instance.new("UIScale"); scale.Parent = panel
	local function fit()
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		scale.Scale = math.min(1, (vp.X - 20) / PW, (vp.Y - 20) / PH)
	end
	fit()

	-- titre + sous-titre + X rouge
	label(panel, { Text = CFG.Title, TextSize = 26, Position = UDim2.fromOffset(18, 6), Size = UDim2.new(1, -90, 0, 34) })
	label(panel, { Text = "🏆 TOP KILLS REWARD", TextSize = 13, TextColor3 = CFG.Gold,
		Position = UDim2.fromOffset(19, 36), Size = UDim2.new(1, -90, 0, 16) })
	local xBtn = Instance.new("TextButton")
	xBtn.Text = ""
	xBtn.AutoButtonColor = false
	xBtn.BackgroundColor3 = Color3.new(1, 1, 1)
	xBtn.BorderSizePixel = 0
	xBtn.Parent = panel
	label(xBtn, { Text = "X", TextSize = 22, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
	local xSlot = make3D(xBtn, Color3.fromRGB(105, 12, 22), Color3.fromRGB(245, 70, 65), Color3.fromRGB(180, 25, 35), 10)
	xSlot.AnchorPoint = Vector2.new(1, 0)
	xSlot.Position = UDim2.new(1, -12, 0, 8)
	xSlot.Size = UDim2.fromOffset(44, 46)

	-- carte principale : l'arme qui tourne + comment la débloquer
	local main = card(panel, { Position = UDim2.fromOffset(14, 64), Size = UDim2.new(1, -28, 0, 170) })
	local vpf = Instance.new("ViewportFrame")
	vpf.Position = UDim2.fromOffset(8, 10)
	vpf.Size = UDim2.fromOffset(150, 150)
	vpf.BackgroundColor3 = Color3.fromRGB(255, 200, 70)
	vpf.BackgroundTransparency = 0.92
	vpf.Ambient = Color3.fromRGB(190, 190, 190)
	vpf.LightColor = Color3.new(1, 1, 1)
	vpf.LightDirection = Vector3.new(-1, -1, -1)
	vpf.ZIndex = 33
	vpf.Parent = main
	corner(vpf, 10)
	local vStroke = Instance.new("UIStroke"); vStroke.Color = CFG.Gold; vStroke.Transparency = 0.55; vStroke.Thickness = 1.5; vStroke.Parent = vpf
	local vCam = Instance.new("Camera")
	vCam.FieldOfView = 40
	vCam.Parent = vpf
	vpf.CurrentCamera = vCam
	local vModel = GUN:Clone()
	vModel.Parent = vpf
	local vParts, vRel = {}, {}
	for _, p in ipairs(vModel:GetDescendants()) do
		if p:IsA("BasePart") then table.insert(vParts, p); table.insert(vRel, p.CFrame) end
	end
	local L = tonumber(GUN:GetAttribute("Length")) or 4
	vCam.CFrame = CFrame.lookAt(Vector3.new(0, L * 0.5, L * 1.45), Vector3.zero)

	local TX = 172
	section(main, "HOW TO UNLOCK", 8, TX, 262)
	label(main, {
		Text = "Be in the <font color=\"#FFC846\">TOP " .. CFG.TopSize .. "</font> of the Kill Leaderboard.\n\n"
			.. "While you stay in the top, you get the Mk47 Mutant in <b>every 1v1 fight</b>.\n\n"
			.. "Drop out of the top and you lose it.",
		RichText = true, TextSize = 14, TextWrapped = true, TextColor3 = Color3.fromRGB(215, 218, 226),
		TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(TX, 36), Size = UDim2.new(1, -(TX + 10), 1, -44) })

	-- ton rang (lu dans le classement affiché)
	local stCard = card(panel, { Position = UDim2.fromOffset(14, 244), Size = UDim2.new(1, -28, 0, 42) })
	local stLbl = label(stCard, { Text = "⏳ Checking your rank…", TextSize = 15, TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), TextWrapped = true })

	-- en petit, discret : la streak donne aussi des armes
	local foot = label(panel, { Text = "", TextSize = 12, TextWrapped = true, TextColor3 = Color3.fromRGB(150, 154, 164),
		TextTransparency = 0.1, TextXAlignment = Enum.TextXAlignment.Center, RichText = true,
		Position = UDim2.fromOffset(20, 294), Size = UDim2.new(1, -40, 0, 46) })

	local spinConn = nil
	local function close()
		gui.Enabled = false
		if spinConn then spinConn:Disconnect(); spinConn = nil end
	end
	xBtn.Activated:Connect(close)
	overlay.Activated:Connect(close)

	local reqId = 0
	local function open()
		fit()
		gui.Enabled = true
		-- texte de la streak (à chaque ouverture : suit StreakRewardsConfig)
		local sg = streakGuns()
		if #sg > 0 then
			local parts = {}
			for _, g in ipairs(sg) do table.insert(parts, string.format("%s (day %d)", g.name, g.day)) end
			foot.Text = string.format("Psst… your Daily Streak can also give you %s <b>forever</b>: %s.",
				#sg == 1 and "a weapon" or (#sg .. " weapons"), table.concat(parts, " · "))
		else
			foot.Text = ""
		end
		-- petite entrée en douceur
		scale.Scale = scale.Scale * 0.92
		TweenService:Create(scale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = scale.Scale / 0.92 }):Play()
		-- l'arme tourne seulement pendant que la fenêtre est ouverte
		if spinConn then spinConn:Disconnect() end
		spinConn = RunService.RenderStepped:Connect(function()
			local rot = CFrame.Angles(0, os.clock() * math.rad(50), 0) * CFrame.Angles(math.rad(18), 0, 0)
			for i, p in ipairs(vParts) do p.CFrame = rot * vRel[i] end
		end)
		-- rang
		stLbl.Text = "⏳ Checking your rank…"
		stLbl.TextColor3 = Color3.new(1, 1, 1)
		reqId += 1
		local my = reqId
		task.spawn(function()
			local data = fetchBoard()
			if my ~= reqId then return end
			if not data then
				stLbl.Text = "Leaderboard not loaded yet, try again in a moment."
				stLbl.TextColor3 = Color3.fromRGB(205, 208, 216)
				return
			end
			for _, e in ipairs(data) do
				if e.userId == LP.UserId then
					stLbl.Text = string.format("✅ You are #%d — the Mk47 is yours in 1v1!", e.rank or 0)
					stLbl.TextColor3 = Color3.fromRGB(120, 235, 150)
					return
				end
			end
			stLbl.TextColor3 = Color3.fromRGB(255, 190, 60)
			local last = data[#data]
			if #data >= CFG.TopSize and last and tonumber(last.kills) then
				local need = math.max(1, (tonumber(last.kills) or 0) - myKills() + 1)
				stLbl.Text = string.format("You are not in the top %d yet: about %d more kills to get in!", CFG.TopSize, need)
			else
				stLbl.Text = "You are not in the top yet: get kills in 1v1 fights to get in!"
			end
		end)
	end
	return { open = open, close = close }
end

-- ════════════════════════════════════════════════════════════════════
-- 🔫 LE PRÉSENTOIR (un par panneau)
-- ════════════════════════════════════════════════════════════════════
local shows = {}   -- [board] = { parts, rel, center, k, emitters, folder }

local function faceOf(board)
	local sg = board:FindFirstChildOfClass("SurfaceGui")
	return sg and sg.Face or Enum.NormalId.Front
end

local function makePart(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do p[k] = v end
	return p
end

local function build(board)
	if shows[board] then return end
	local face = faceOf(board)
	local n = board.CFrame:VectorToWorldSpace(Vector3.FromNormalId(face))
	n = Vector3.new(n.X, 0, n.Z)
	if n.Magnitude < 0.2 then return end   -- écran tourné vers le haut / le bas : on ne sait pas où est « devant »
	n = n.Unit
	local width = (face == Enum.NormalId.Front or face == Enum.NormalId.Back) and board.Size.X or board.Size.Z
	local thick = (face == Enum.NormalId.Front or face == Enum.NormalId.Back) and board.Size.Z or board.Size.X
	local k = math.clamp(width / 13.06, 0.5, 2)

	local holder = board.Parent or board
	-- le sol devant le panneau
	local base = board.Position + n * (thick / 2 + CFG.Front * k)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = { holder }
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ignore, pl.Character) end end
	params.FilterDescendantsInstances = ignore
	local hit = Workspace:Raycast(base, Vector3.new(0, -120, 0), params)
	local groundY = hit and hit.Position.Y or (board.Position.Y - board.Size.Y / 2)
	local center = Vector3.new(base.X, groundY + CFG.Height * k, base.Z)

	local folder = Instance.new("Model")
	folder.Name = "KillTopShowcase"

	-- l'arme (copie locale, mise à l'échelle)
	local gun = GUN:Clone()
	local f = (CFG.Length * k) / math.max(0.5, tonumber(GUN:GetAttribute("Length")) or 4)
	local parts, rel = {}, {}
	for _, p in ipairs(gun:GetDescendants()) do
		if p:IsA("BasePart") then
			local r = p.CFrame
			p.Size = p.Size * f
			local sm = p:FindFirstChildOfClass("SpecialMesh")
			if sm then sm.Scale = sm.Scale * f end
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			table.insert(parts, p)
			table.insert(rel, CFrame.new(r.Position * f) * r.Rotation)
		end
	end
	gun.Parent = folder

	-- socle lumineux + particules qui sortent du sol
	local ground = Vector3.new(center.X, groundY, center.Z)
	local disk = makePart({ Name = "Glow", Shape = Enum.PartType.Cylinder, Material = Enum.Material.Neon,
		Color = CFG.Gold, Transparency = 0.7, Size = Vector3.new(0.12, 5.5 * k, 5.5 * k),
		CFrame = CFrame.new(ground + Vector3.new(0, 0.07, 0)) * CFrame.Angles(0, 0, math.rad(90)) })
	disk.Parent = folder
	local emitPart = makePart({ Name = "Particles", Transparency = 1, Size = Vector3.new(4.5 * k, 0.2, 4.5 * k),
		CFrame = CFrame.new(ground + Vector3.new(0, 0.15, 0)) })
	emitPart.Parent = folder
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.EmissionDirection = Enum.NormalId.Top
	sparks.Rate = 16
	sparks.Lifetime = NumberRange.new(1.4, 2.4)
	sparks.Speed = NumberRange.new(2.5 * k, 5 * k)
	sparks.SpreadAngle = Vector2.new(8, 8)
	sparks.Acceleration = Vector3.new(0, 1, 0)
	sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35 * k), NumberSequenceKeypoint.new(1, 0) })
	sparks.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	sparks.LightEmission = 1
	sparks.Color = ColorSequence.new(CFG.Gold, Color3.fromRGB(255, 250, 220))
	sparks.Parent = emitPart
	local glow = Instance.new("ParticleEmitter")
	glow.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	glow.EmissionDirection = Enum.NormalId.Top
	glow.Rate = 6
	glow.Lifetime = NumberRange.new(2, 3)
	glow.Speed = NumberRange.new(1 * k, 2 * k)
	glow.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9 * k), NumberSequenceKeypoint.new(0.5, 0.6 * k), NumberSequenceKeypoint.new(1, 0) })
	glow.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1) })
	glow.LightEmission = 1
	glow.Color = ColorSequence.new(Color3.fromRGB(255, 170, 40))
	glow.Parent = emitPart

	-- point fixe : lumière, prompt et étiquette
	local anchor = makePart({ Name = "Anchor", Transparency = 1, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(center) })
	anchor.Parent = folder
	local light = Instance.new("PointLight")
	light.Color = CFG.Gold
	light.Brightness = 1.2
	light.Range = 10 * k
	light.Parent = anchor
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(220, 46)
	bb.StudsOffset = Vector3.new(0, 2.3 * k, 0)
	bb.MaxDistance = 70
	bb.LightInfluence = 0
	bb.Parent = anchor
	label(bb, { Text = "🏆 TOP " .. CFG.TopSize .. " KILLS REWARD", TextSize = 14, TextColor3 = CFG.Gold,
		TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.4, Size = UDim2.new(1, 0, 0, 18), ZIndex = 1 })
	label(bb, { Text = CFG.Title, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.4,
		Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 26), ZIndex = 1 })
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "How to unlock"
	prompt.ObjectText = "Mk47 Mutant"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = math.max(9, 10 * k)
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.Parent = anchor
	prompt.Triggered:Connect(function()
		if not ui then ui = buildUI() end
		ui.open()
	end)

	folder.Parent = holder
	shows[board] = { parts = parts, rel = rel, center = center, k = k, emitters = { sparks, glow }, folder = folder, on = true }
	board.AncestryChanged:Connect(function(_, parent)
		if parent == nil or not board:IsDescendantOf(Workspace) then
			local s = shows[board]
			shows[board] = nil
			if s and s.folder then s.folder:Destroy() end
		end
	end)
end

local function isBoard(d) return d:IsA("BasePart") and CFG.BoardNames[d.Name] == true end

-- animation : seulement près de la caméra (une seule boucle pour tous les présentoirs)
local tmp = {}
RunService.Heartbeat:Connect(function()
	if next(shows) == nil then return end
	local cam = Workspace.CurrentCamera
	local cpos = cam and cam.CFrame.Position or Vector3.zero
	local t = os.clock()
	for board, s in pairs(shows) do
		local near = (s.center - cpos).Magnitude < CFG.AnimDist
		if near ~= s.on then
			s.on = near
			for _, e in ipairs(s.emitters) do e.Enabled = near end
		end
		if near then
			local cf = CFrame.new(s.center + Vector3.new(0, math.sin(t * CFG.FloatSpeed) * CFG.FloatAmp * s.k, 0))
				* CFrame.Angles(0, t * math.rad(CFG.SpinSpeed), 0) * CFrame.Angles(math.rad(CFG.Tilt), 0, 0)
			table.clear(tmp)
			for i, r in ipairs(s.rel) do tmp[i] = cf * r end
			Workspace:BulkMoveTo(s.parts, tmp, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end
end)

-- panneaux déjà là + maps chargées plus tard
task.spawn(function()
	task.wait(1)
	for _, d in ipairs(Workspace:GetDescendants()) do
		if isBoard(d) then task.spawn(build, d) end
	end
end)
Workspace.DescendantAdded:Connect(function(d)
	if isBoard(d) then
		task.wait(0.5)   -- le reste de la map arrive en même temps (sol pour le rayon)
		if d.Parent then build(d) end
	end
end)
