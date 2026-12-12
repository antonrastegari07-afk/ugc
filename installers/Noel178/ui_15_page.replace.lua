-- ════════════════════════════════════════════════════════════════
-- 🔨 [Noel178] PAGE « SHOCKWAVE HAMMER » (clic sur la carte du marteau)
--    Ton propre perso (copie dans une vue 3D) tient le marteau et fait le REBOND en boucle :
--    pirouette + salto + pieds sur la masse + onde de choc + envol, avec les effets (faits en pièces : les
--    particules ne s'affichent pas dans une vue 3D). Normal et doré à tour de rôle.
--    Purement visuel : rien n'est envoyé au serveur (sauf si tu cliques sur le prix = achat normal).
-- ════════════════════════════════════════════════════════════════
do
	local RED_LO = Color3.fromRGB(200, 20, 36)
	local page = new("Frame", { Name = "HammerPage", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -28, 1, -28), BackgroundColor3 = Color3.fromRGB(10, 6, 14), BackgroundTransparency = 0,
		Visible = false, ZIndex = 50, Active = true }, panel)
	corner(page, 16)
	-- 🖼️ la vue 3D
	local holder = new("Frame", { Name = "View", Position = UDim2.fromOffset(24, 24), Size = UDim2.fromOffset(380, 524),
		BackgroundColor3 = WHITE, ZIndex = 51, ClipsDescendants = true }, page)
	corner(holder, 14)
	stroke(holder, GOLD, 3)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(150, 22, 34), Color3.fromRGB(34, 6, 12)) }, holder)
	local holderBg = new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop,
		ZIndex = 51, Visible = false }, holder)
	corner(holderBg, 14)
	local vp = new("ViewportFrame", { Name = "Viewport", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 52,
		Ambient = Color3.fromRGB(150, 140, 165), LightColor = Color3.fromRGB(255, 240, 220),
		LightDirection = Vector3.new(-0.45, -0.9, -0.6) }, holder)
	corner(vp, 14)
	local cam3 = new("Camera", { FieldOfView = 30 }, vp)
	vp.CurrentCamera = cam3
	local noView = label(holder, { Text = "🔨", TextScaled = true, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45),
		Size = UDim2.fromOffset(170, 170), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 53, Visible = false })
	-- 🥇 en haut de la vue : quel marteau tu regardes (normal / doré)
	local topFade = new("Frame", { Name = "EditionFade", Size = UDim2.new(1, 0, 0, 90), BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0, ZIndex = 53 }, holder)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) }) }, topFade)
	local edition = label(topFade, { Name = "Edition", Text = "", FontFace = F.Black, TextSize = 28, TextColor3 = WHITE,
		Position = UDim2.fromOffset(10, 12), Size = UDim2.new(1, -20, 0, 34), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 54 })
	H.tstroke(edition, 2.4, DARKRED)
	local edSub = label(topFade, { Name = "EditionSub", Text = "", FontFace = F.Semi, TextSize = 18, TextColor3 = Color3.fromRGB(235, 225, 235),
		Position = UDim2.fromOffset(10, 46), Size = UDim2.new(1, -20, 0, 22), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 54 })
	H.tstroke(edSub, 1.6)

	-- 📝 à droite : titre, « TOOL », explications
	local title = label(page, { Text = "SHOCKWAVE HAMMER", FontFace = F.Black, TextSize = 50, Position = UDim2.fromOffset(432, 26),
		Size = UDim2.fromOffset(560, 64), ZIndex = 52, TextScaled = true })
	new("UITextSizeConstraint", { MaxTextSize = 50 }, title)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(GOLD_HI, GOLD) }, title)
	H.tstroke(title, 2.5, DARKRED)
	local tag = new("Frame", { Position = UDim2.fromOffset(434, 96), Size = UDim2.fromOffset(76, 30), BackgroundColor3 = Color3.fromRGB(20, 8, 8),
		ZIndex = 52 }, page)
	corner(tag, 15)
	stroke(tag, GOLD, 2)
	local tagL = label(tag, { Text = "TOOL", TextSize = 20, TextColor3 = GOLD_HI, Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 53 })
	H.tstroke(tagL, 1.4)
	local sub = label(page, { Text = "", FontFace = F.Semi, TextSize = 21,
		TextColor3 = Color3.fromRGB(225, 210, 220), Position = UDim2.fromOffset(522, 96), Size = UDim2.fromOffset(470, 30), ZIndex = 52 })
	local list = new("Frame", { Position = UDim2.fromOffset(432, 146), Size = UDim2.fromOffset(570, 300), BackgroundTransparency = 1, ZIndex = 52 }, page)
	new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	local lines = {}
	for k = 1, 4 do
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1, LayoutOrder = k, ZIndex = 52 }, list)
		local dot = new("Frame", { Position = UDim2.fromOffset(2, 11), Size = UDim2.fromOffset(12, 12), Rotation = 45,
			BackgroundColor3 = k % 2 == 1 and RED_LO or GOLD, BorderSizePixel = 0, ZIndex = 53 }, row)
		corner(dot, 3)
		local l = label(row, { Text = "", FontFace = F.Semi, TextSize = 23, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
			Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -26, 1, 0), ZIndex = 53 })
		H.tstroke(l, 1.2)
		lines[k] = { row = row, l = l }
	end
	local status = label(page, { Text = "", FontFace = F.Black, TextSize = 28, TextColor3 = GOLD_HI, Position = UDim2.fromOffset(432, 452),
		Size = UDim2.fromOffset(570, 34), ZIndex = 52 })
	H.tstroke(status, 2)
	-- boutons : RETOUR + prix (vert quand tu peux l'acheter)
	local backB, _, backSlot = H.button3D(page, "◀ BACK", COL.red, UDim2.fromOffset(170, 62), 28)
	backSlot.AnchorPoint = Vector2.new(1, 1)
	backSlot.Position = UDim2.new(1, -24, 1, -20)
	backSlot.ZIndex = 54
	backB.ZIndex = 54
	local buyB, _, buySlot, buyGrad, buyEdge = H.button3D(page, "", COL.green, UDim2.fromOffset(230, 62), 30)
	buySlot.AnchorPoint = Vector2.new(1, 1)
	buySlot.Position = UDim2.new(1, -210, 1, -20)
	buySlot.ZIndex = 54
	buyB.ZIndex = 54
	local buyIcon = H.coinIcon(buyB, UDim2.fromOffset(34, 34), UDim2.new(0.5, -60, 0.5, 0), Vector2.new(0, 0.5), 56)
	local buyL = label(buyB, { Text = "", FontFace = F.Black, TextSize = 30, ZIndex = 56 })
	H.tstroke(buyL, 2)

	local function hcfg()
		local ok, res = pcall(function() return require(ReplicatedStorage:FindFirstChild("HAMMER_CONFIG")) end)
		return ok and type(res) == "table" and res or {}
	end
	-- 🎬 animations du marteau : IDs de HAMMER_CONFIG ▸ Animations (en Studio : les KeyframeSequences de l'installeur)
	local animCache = {}
	local function animId(key)
		if animCache[key] ~= nil then return animCache[key] or nil end
		local id
		local v = (hcfg().Animations or {})[key]
		if type(v) == "number" then v = tostring(v) end
		if type(v) == "string" and v ~= "" then id = v:find("://") and v or ("rbxassetid://" .. v) end
		if not id and select(2, pcall(function() return SVC.RunService:IsStudio() end)) == true then
			pcall(function()
				local f = ReplicatedStorage:FindFirstChild("NpcAnimations")
				f = f and f:FindFirstChild("ShockwaveHammer")
				local kfs = f and f:FindFirstChild("Hammer_" .. key)
				if kfs then id = game:GetService("KeyframeSequenceProvider"):RegisterKeyframeSequence(kfs) end
			end)
		end
		animCache[key] = id or false
		return id
	end
	local function palette(gold)
		local P = (hcfg().Colors or {})[gold and "Gold" or "Normal"] or {}
		return { red = P.Red or RED_LO, gold = P.Gold or GOLD, green = P.Green or Color3.fromRGB(60, 210, 110),
			core = P.Core or Color3.fromRGB(255, 246, 230), snow = P.Snow or WHITE }
	end

	local live = nil
	local function stopLive()
		if not live then return end
		live.alive = false
		for _, t in pairs(live.tracks) do pcall(function() t:Stop(0) end) end
		if live.wm then live.wm:Destroy() end
		live = nil
	end

	-- ✨ effets de la vue 3D : de petites pièces fluo qu'on fait grandir / bouger / disparaître (une seule liste)
	local function fxPart(L, shape, size, color, tr)
		if #L.items > 140 then return nil end
		return new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
			Material = Enum.Material.Neon, Shape = shape or Enum.PartType.Block, Size = size, Color = color,
			Transparency = tr or 0, CFrame = CFrame.new(0, -500, 0) }, L.fx)
	end
	local function add(L, it) if it.p then it.t = 0 table.insert(L.items, it) end return it end
	-- anneau = segments posés en cercle qui s'élargit
	local function ring(L, center, r0, r1, life, color, n, thick, tr0, delay)
		local parts = {}
		for _ = 1, n or 18 do
			local p = fxPart(L, Enum.PartType.Block, Vector3.new(0.3, thick or 0.14, 1), color, 1)
			if not p then break end
			table.insert(parts, p)
		end
		table.insert(L.items, { ring = parts, c = center, r0 = r0, r1 = r1, life = life, tr0 = tr0 or 0.05, t = -(delay or 0),
			thick = thick or 0.14 })
	end
	local function flash(L, pos, s0, s1, life, color, tr0, squashY)
		add(L, { p = fxPart(L, Enum.PartType.Ball, Vector3.one * s0, color, tr0 or 0.1), pos = pos, s0 = Vector3.new(s0, s0 * (squashY or 1), s0),
			s1 = Vector3.new(s1, s1 * (squashY or 1), s1), life = life, tr0 = tr0 or 0.1, tr1 = 1 })
	end
	local function aim(d)          -- rotation qui pointe l'axe Z vers d (sans souci à la verticale)
		d = d.Magnitude > 1e-4 and d.Unit or Vector3.zAxis
		return CFrame.lookAt(Vector3.zero, d, math.abs(d.Y) > 0.98 and Vector3.xAxis or Vector3.yAxis).Rotation
	end
	local function streak(L, from, dir, len, width, speed, life, color, tr0, grav)
		local rot = aim(dir)
		add(L, { p = fxPart(L, Enum.PartType.Block, Vector3.new(width, width, len), color, tr0 or 0.2), pos = from, rot = rot,
			vel = dir * speed, grav = grav, s0 = Vector3.new(width, width, len), s1 = Vector3.new(width * 0.4, width * 0.4, len * 0.6),
			life = life, tr0 = tr0 or 0.2, tr1 = 1 })
	end

	-- arc de croissant : quelques segments posés sur un bout de cercle qui file vers l'extérieur
	local function crescent(L, center, a, span, r0, r1, life, color, n, y)
		local parts = {}
		for _ = 1, n or 5 do
			local p = fxPart(L, Enum.PartType.Block, Vector3.new(0.3, 0.12, 0.6), color, 1)
			if not p then break end
			table.insert(parts, p)
		end
		table.insert(L.items, { arc = parts, c = center, a = a, span = span, r0 = r0, r1 = r1, life = life, t = 0, y = y or 0.4 })
	end
	-- cailloux qui jaillissent du sol, restent un instant puis s'enfoncent
	local function rock(L, pos, out, size, color)
		local p = fxPart(L, Enum.PartType.Block, size, color, 0)
		if not p then return end
		p.Material = Enum.Material.Snow
		local final = CFrame.lookAt(pos, pos + out) * CFrame.Angles(-math.rad(L.rnd:NextNumber(30, 55)), L.rnd:NextNumber(-0.4, 0.4), 0)
			+ Vector3.new(0, size.Y * 0.18, 0)
		add(L, { p = p, life = 1.3, fn = function(it)
			local t, sink = it.t, Vector3.new(0, -(size.Y + 0.4), 0)
			local cf = t < 0.09 and (final + sink * (1 - t / 0.09)) or (t < 0.85 and final or final + sink * math.min(1, (t - 0.85) / 0.4))
			it.p.CFrame = cf
		end })
	end

	local function slamFX(L, pos)
		local P = L.P
		local main = L.gold and P.gold or P.red
		local rnd = L.rnd
		flash(L, pos + Vector3.new(0, 0.6, 0), 1, 6, 0.12, WHITE, 0.05)
		-- croissants de souffle tout autour (2 vagues) + une onde fine au sol
		local off = rnd:NextNumber(0, math.pi * 2)
		for k = 1, 9 do
			crescent(L, pos, off + k / 9 * math.pi * 2, 0.55, 0.8, 9, 0.3, k % 2 == 0 and WHITE or main, 5, 0.35)
			crescent(L, pos, off + (k + 0.5) / 9 * math.pi * 2, 0.4, 0.5, 6, 0.36, L.gold and P.core or P.snow, 4, 0.7)
		end
		ring(L, pos + Vector3.new(0, 0.08, 0), 0.6, 8, 0.32, main, 20, 0.08, 0.35)
		-- le sol se soulève : cailloux penchés vers l'extérieur + mottes projetées
		for k = 1, 8 do
			local a = k / 8 * math.pi * 2 + rnd:NextNumber(-0.2, 0.2)
			local d = Vector3.new(math.cos(a), 0, math.sin(a))
			local s = rnd:NextNumber(0.85, 1.2)
			rock(L, pos + d * rnd:NextNumber(3.8, 4.6), d, Vector3.new(rnd:NextNumber(1.1, 1.8), rnd:NextNumber(1, 1.6), rnd:NextNumber(0.9, 1.5)) * s,
				P.snow:Lerp(Color3.fromRGB(150, 165, 185), rnd:NextNumber(0, 0.35)))
		end
		for _ = 1, 6 do
			local a = rnd:NextNumber(0, math.pi * 2)
			local s = rnd:NextNumber(0.3, 0.6)
			local it = add(L, { p = fxPart(L, Enum.PartType.Block, Vector3.one * s, P.snow, 0), pos = pos + Vector3.new(0, 0.4, 0),
				rot = CFrame.Angles(rnd:NextNumber(0, 6), rnd:NextNumber(0, 6), 0), spin = rnd:NextNumber(-9, 9),
				vel = Vector3.new(math.cos(a) * rnd:NextNumber(7, 13), rnd:NextNumber(10, 16), math.sin(a) * rnd:NextNumber(7, 13)),
				grav = Vector3.new(0, -48, 0), s0 = Vector3.one * s, s1 = Vector3.one * s * 0.6, life = 0.7, tr0 = 0, tr1 = 0.8 })
			if it.p then it.p.Material = Enum.Material.Snow end
		end
		for k = 1, 10 do                             -- étincelles en traits, en éventail vers le haut
			local a = (k / 10) * math.pi * 2 + rnd:NextNumber(-0.2, 0.2)
			local d = Vector3.new(math.cos(a), rnd:NextNumber(0.4, 1.0), math.sin(a)).Unit
			streak(L, pos + d * 0.8, d, 1.6, 0.07, 36, 0.2, k % 2 == 0 and WHITE or P.gold, 0.1)
		end
		for k = 1, 6 do                              -- REBOND : colonne de vent sous les pieds
			local a = (k / 6) * math.pi * 2
			streak(L, pos + Vector3.new(math.cos(a) * 1.2, 0.3, math.sin(a) * 1.2), Vector3.yAxis, 2.2, 0.07, 32, 0.22, WHITE, 0.35)
		end
		local cols = L.gold and { P.gold, P.core } or { P.red, P.gold, P.green }
		for k = 1, 8 do                              -- éclats colorés
			local a = rnd:NextNumber(0, math.pi * 2)
			local v = Vector3.new(math.cos(a) * rnd:NextNumber(8, 14), rnd:NextNumber(9, 16), math.sin(a) * rnd:NextNumber(8, 14))
			local s = rnd:NextNumber(0.2, 0.36)
			add(L, { p = fxPart(L, Enum.PartType.Block, Vector3.one * s, cols[k % #cols + 1], 0), pos = pos + Vector3.new(0, 0.4, 0),
				rot = CFrame.Angles(rnd:NextNumber(0, 6), rnd:NextNumber(0, 6), 0), spin = rnd:NextNumber(-9, 9),
				vel = v, grav = Vector3.new(0, -55, 0), s0 = Vector3.one * s, s1 = Vector3.one * s * 0.3, life = rnd:NextNumber(0.5, 0.8), tr0 = 0, tr1 = 0.6 })
		end
		if not L.gold then                           -- un peu de neige qui retombe
			for _ = 1, 8 do
				local a = rnd:NextNumber(0, math.pi * 2)
				add(L, { p = fxPart(L, Enum.PartType.Ball, Vector3.one * 0.25, P.snow, 0.1), pos = pos + Vector3.new(0, 0.5, 0),
					vel = Vector3.new(math.cos(a) * rnd:NextNumber(3, 7), rnd:NextNumber(6, 11), math.sin(a) * rnd:NextNumber(3, 7)),
					grav = Vector3.new(0, -14, 0), s0 = Vector3.one * 0.25, s1 = Vector3.one * 0.18, life = 1.1, tr0 = 0.1, tr1 = 1 })
			end
		end
	end
	-- rechargé : des filets d'énergie sont aspirés dans la masse, puis étoile à 4 branches
	local function readyFX(L)
		local c = L.center and L.center.WorldPosition
		if not c then return end
		local col = L.gold and L.P.gold or L.P.red
		for _ = 1, 10 do
			local d = L.rnd:NextUnitVector()
			streak(L, c + d * 3, -d, 0.9, 0.06, 14, 0.2, L.P.core, 0.2)
		end
		task.delay(0.2, function()
			if live ~= L or not L.center then return end
			local p0 = L.center.WorldPosition
			local camRot = cam3.CFrame.Rotation
			for _, z in ipairs({ 0, math.pi / 2 }) do
				add(L, { p = fxPart(L, Enum.PartType.Block, Vector3.new(0.14, 4, 0.14), WHITE, 0), pos = p0,
					rot = camRot * CFrame.Angles(0, 0, z + math.pi / 4), spin = 1.2,
					s0 = Vector3.new(0.16, 4.4, 0.16), s1 = Vector3.new(0.02, 0.4, 0.02), life = 0.34, tr0 = 0, tr1 = 0.6 })
			end
			flash(L, p0, 0.6, 3, 0.26, col, 0.3)
			for _ = 1, 8 do
				local d = L.rnd:NextUnitVector()
				add(L, { p = fxPart(L, Enum.PartType.Ball, Vector3.one * 0.05, L.P.core, 0), pos = p0 + d * 0.4,
					vel = d * L.rnd:NextNumber(3, 6), s0 = Vector3.one * 0.3, s1 = Vector3.one * 0.02, life = 0.45, tr0 = 0, tr1 = 0.4, pop = true })
			end
		end)
	end

	-- 🔨 le marteau dans la main (même moteur que le vrai outil : Torso → Handle, C1 = GripC1)
	local function attachHammer(L, gold)
		if L.hammer then L.hammer:Destroy() L.hammer = nil end
		if L.grip then L.grip:Destroy() L.grip = nil end
		local pf = ReplicatedStorage:FindFirstChild("ShockwaveHammerPreview")
		local src = pf and (pf:FindFirstChild(gold and "Gold" or "Normal") or pf:FindFirstChild("Normal"))
		if not src or not L.torso then return end
		local s = src:Clone()
		local handle = s:FindFirstChild("Handle")
		if not handle then s:Destroy() return end
		for _, d in ipairs(s:GetDescendants()) do
			if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.Massless, d.CastShadow = false, false, true, false end
		end
		local c1 = s:GetAttribute("GripC1")
		L.grip = new("Motor6D", { Name = "HammerGripLocal", Part0 = L.torso, Part1 = handle, C0 = CFrame.new(),
			C1 = typeof(c1) == "CFrame" and c1 or CFrame.new() }, L.torso)
		s.Parent = L.clone
		L.hammer, L.center, L.medal = s, handle:FindFirstChild("HeadCenter"), handle:FindFirstChild("Motor_Medal")
		L.gold, L.P, L.md, L.lastC = gold, palette(gold), nil, nil
		local gc = tonumber(hcfg().GoldCount) or 150
		edition.Text = gold and "★ GOLDEN EDITION ★" or "CLASSIC EDITION"
		edition.TextColor3 = gold and GOLD_HI or WHITE
		edSub.Text = gold and ("Only serial numbers #1 to #" .. H.commas(gc) .. "!") or ("Serial numbers #" .. H.commas(gc + 1) .. " and up")
	end

	-- 🧍 copie de TON perso + le marteau
	local function buildView()
		stopLive()
		local L = { alive = true, tracks = {}, t = 0, cyc = 0, items = {}, rnd = Random.new(), gold = false, round = 0 }
		live = L
		L.wm = new("WorldModel", {}, vp)
		L.fx = new("Folder", { Name = "FX" }, L.wm)
		local snowGround = new("Part", { Name = "Ground", Anchored = true, CanCollide = false, CastShadow = false,
			Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 18, 18), Color = Color3.fromRGB(235, 242, 252),
			Material = Enum.Material.SmoothPlastic, CFrame = CFrame.new(0, -0.2, 0) * CFrame.Angles(0, 0, math.pi / 2) }, L.wm)
		snowGround.Transparency = 0.1
		local ch = player.Character
		local clone
		if ch then
			local was = ch.Archivable
			pcall(function()
				ch.Archivable = true
				clone = ch:Clone()
			end)
			pcall(function() ch.Archivable = was end)
		end
		local root = clone and (clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart)
		if not clone or not root then
			if clone then clone:Destroy() end
			clone = nil
		end
		if clone then
			for _, d in ipairs(clone:GetDescendants()) do
				if d:IsA("LuaSourceContainer") or d:IsA("Tool") or d:IsA("Sound") or d:IsA("ForceField") or d:IsA("BillboardGui")
					or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Constraint") or d.Name == "HammerGripLocal"
					or d.Name == "HammerGrip" or d.Name == "RightGrip" or d.Name == "HammerBounce" or d.Name:sub(1, 3) == "FX_" then
					pcall(function() d:Destroy() end)
				end
			end
			for _, d in ipairs(clone:GetDescendants()) do
				if d:IsA("BasePart") then d.Anchored = d == root d.CanCollide = false end
			end
			local hum = clone:FindFirstChildOfClass("Humanoid")
			if hum then
				pcall(function() hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end)
				if not hum:FindFirstChildOfClass("Animator") then new("Animator", {}, hum) end
			end
			L.base = CFrame.new(0, 3, 0)
			clone:PivotTo(L.base)
			clone.Parent = L.wm
			L.clone, L.root = clone, root
			L.torso = clone:FindFirstChild("Torso") or clone:FindFirstChild("UpperTorso")
			attachHammer(L, false)
			local an = hum and hum:FindFirstChildOfClass("Animator")
			if an then
				for _, k in ipairs({ "Idle", "Air", "Bounce" }) do
					local id = animId(k)
					if id then
						local ok, tr = pcall(function() return an:LoadAnimation(new("Animation", { AnimationId = id })) end)
						if ok and tr then
							tr.Priority = ({ Idle = Enum.AnimationPriority.Action, Air = Enum.AnimationPriority.Action2,
								Bounce = Enum.AnimationPriority.Action4 })[k]
							tr.Looped = k ~= "Bounce"
							L.tracks[k] = tr
						end
					end
				end
				if L.tracks.Idle then L.tracks.Idle:Play(0.1) end
			end
			L.look = Vector3.new(0, 4.6, 0)
			L.dist = 27
		else
			-- pas de perso (mort / chargement) : le marteau seul, qui tourne
			local pf = ReplicatedStorage:FindFirstChild("ShockwaveHammerPreview")
			local src = pf and pf:FindFirstChild("Normal")
			if src then
				local s = src:Clone()
				for _, d in ipairs(s:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end
				s.Parent = L.wm
				local ok, cf, size = pcall(function() return s:GetBoundingBox() end)
				L.look = ok and cf.Position or Vector3.zero
				L.dist = ok and math.max(size.X, size.Y, size.Z) * 2.4 or 10
				L.spinModel = s
			end
			snowGround:Destroy()
		end
		noView.Visible = L.look == nil
		topFade.Visible = L.clone ~= nil and L.hammer ~= nil
	end

	local function fill()
		local v = view
		local i = hammerInfo.i
		local tier = i and TIERS[i]
		local own = v and v.owned and i and v.owned[i]
		local gc = tonumber(hcfg().GoldCount) or 150
		sub.Text = "Mythic · Tier " .. tostring(i or "?") .. " of the Christmas Pass"
		local txt = {
			"It's a TOOL you keep forever: it stays in your backpack, even after you respawn.",
			"Click (or press Q) to BOUNCE: a backflip, a shockwave under your feet, and you launch forward! Works in the air too.",
			"Every hammer has its own serial number on its medal. The first " .. H.commas(gc) .. " are GOLDEN!",
			"Golden hammers sparkle and leave a trail of golden stars when you move.",
		}
		for k, ln in ipairs(lines) do ln.l.Text = txt[k] or "" ln.row.Visible = txt[k] ~= nil end
		local soonT = v and v.soon and i and v.soon[i]
		status.Text = own and "✓ You own it!" or soonT and "Coming soon!" or
			(v and v.nextTier == i) and "Ready to unlock!" or ("Unlock tiers 1 to " .. tostring((i or 1) - 1) .. " first!")
		status.TextColor3 = own and OK_GOLD or GOLD_HI
		buySlot.Visible = tier ~= nil and not own and not soonT
		if buySlot.Visible then
			local can = v and v.active and v.nextTier == i and (v.coins or 0) >= (tier.Cost or 0)
			H.recolor(buyGrad, buyEdge, can and COL.green or COL.dark)
			H.centerRow(buyIcon, buyL, H.commas(tier.Cost or 0), 30, 34, 8)
		end
		local bgId = tier and (img(tier.Background) or img((UI.CardBackgrounds or {})[tier.Rarity or "mythic"]))
		holderBg.Image = bgId or ""
		holderBg.Visible = bgId ~= nil
	end

	function hammerInfo.open()
		if not hammerInfo.i then return end
		sound("Open", 0.35)
		fill()
		page.Visible = true
		hammerInfo.hintDone = true
		buildView()
		padSelect(backB)
	end
	function hammerInfo.close()
		if not page.Visible then return end
		page.Visible = false
		stopLive()
		local c = hammerInfo.i and cards[hammerInfo.i]
		if isOpen and c then padSelect(c.info) end
	end
	function hammerInfo.visible() return page.Visible end

	-- 🎬 une boucle de 3,2 s : repos, puis le rebond complet (avec le vrai minutage du jeu)
	local CYC, START = 3.2, 0.6
	local function hopY(bt)
		if bt < 0.2 or bt > 1.7 then return 0 end
		if bt < 0.8 then local u = (bt - 0.5) / 0.3 return math.max(0, 2.2 * (1 - u * u)) end
		local u = (bt - 1.25) / 0.45
		return math.max(0, 5.5 * (1 - u * u))
	end
	local function stepView(L, dt)
		L.t += dt
		if L.spinModel then
			local a = L.t * 0.8
			cam3.CFrame = CFrame.lookAt(L.look + Vector3.new(math.sin(a) * L.dist, L.dist * 0.15, -math.cos(a) * L.dist), L.look)
			return
		end
		if not L.look then return end
		local a = math.rad(30) + math.sin(L.t * 0.45) * math.rad(20)
		cam3.CFrame = CFrame.lookAt(L.look + Vector3.new(math.sin(a) * L.dist, 1.6, -math.cos(a) * L.dist), L.look)
		if not L.root then return end
		local prev = L.cyc
		L.cyc += dt
		if L.cyc >= CYC then
			L.cyc -= CYC
			prev = -1
			L.round += 1
			if L.round % 2 == 0 then                       -- normal et doré à tour de rôle (tous les 2 rebonds)
				attachHammer(L, not L.gold)
				if L.center then flash(L, L.center.WorldPosition, 0.5, 3.5, 0.3, L.P.gold, 0.3) end
			end
		end
		local bt, pb = L.cyc - START, prev - START
		local function crossed(x) return pb < x and bt >= x end
		if crossed(0) then
			if L.tracks.Bounce then L.tracks.Bounce:Play(0.05) end
		end
		if crossed(0.8) and L.center then
			local c = L.center.WorldPosition
			slamFX(L, Vector3.new(c.X, 0.05, c.Z))
		end
		if crossed(1.12) and L.tracks.Air then L.tracks.Air:Play(0.15) end
		if crossed(1.7) then
			if L.tracks.Air then L.tracks.Air:Stop(0.2) end
			ring(L, Vector3.new(0, 0.1, 0), 0.8, 4, 0.35, L.P.snow, 14, 0.1, 0.3)
		end
		if crossed(2.3) then readyFX(L) end
		L.root.CFrame = L.base + Vector3.new(0, hopY(bt), 0)
		-- traînée de la masse (pendant le tour, le salto et l'envol) + étincelles dorées qui restent derrière
		local c = L.center and L.center.WorldPosition
		if c then
			local trailOn = bt >= 0 and bt < 1.5
			if trailOn and L.lastC and (c - L.lastC).Magnitude > 0.05 then
				local d = c - L.lastC
				local main = (L.gold or math.floor(L.t * 20) % 2 == 0) and L.P.gold or L.P.red
				add(L, { p = fxPart(L, Enum.PartType.Block, Vector3.new(0.7, 0.16, d.Magnitude), main, 0.15),
					pos = (c + L.lastC) / 2, rot = aim(d),
					s0 = Vector3.new(0.9, 0.16, d.Magnitude + 0.1), s1 = Vector3.new(0.1, 0.05, d.Magnitude), life = 0.3, tr0 = 0.15, tr1 = 1 })
			end
			L.lastC = c
			L.nextGlint = L.nextGlint or 0
			if L.t >= L.nextGlint then
				L.nextGlint = L.t + (L.gold and L.rnd:NextNumber(0.06, 0.16) or L.rnd:NextNumber(0.3, 0.7))
				local o = Vector3.new(L.rnd:NextNumber(-1, 1), L.rnd:NextNumber(-0.6, 0.6), L.rnd:NextNumber(-1, 1))
				local s = L.gold and L.rnd:NextNumber(0.25, 0.45) or 0.25
				add(L, { p = fxPart(L, Enum.PartType.Ball, Vector3.one * 0.05, L.P.core, 0), pos = c + o,
					vel = (L.gold and trailOn) and Vector3.new(0, -1.5, 0) or nil, s0 = Vector3.one * s, s1 = Vector3.one * 0.02,
					life = L.gold and 0.7 or 0.4, tr0 = 0, tr1 = 0.4, pop = true })
			end
		end
		-- lignes de vitesse sobres pendant le salto et l'envol (comme dans les animés)
		if bt > 0.3 and bt < 1.25 and L.torso then
			L.nextLine = L.nextLine or 0
			if L.t >= L.nextLine then
				L.nextLine = L.t + 0.045
				local tp = L.torso.Position
				local a = L.rnd:NextNumber(0, math.pi * 2)
				local r = L.rnd:NextNumber(1.8, 2.8)
				local from = tp + Vector3.new(math.cos(a) * r, L.rnd:NextNumber(-2, 2), math.sin(a) * r)
				streak(L, from, Vector3.new(0, -1, 0), L.rnd:NextNumber(1.6, 2.6), 0.05, 10, 0.16, WHITE, 0.45)
			end
		end
		-- médaillon : pend toujours vers le sol, avec un peu de retard (il se balance)
		local m = L.medal
		if m and m.Part0 then
			local pivotCF = m.Part0.CFrame * m.C0
			local want = pivotCF:VectorToObjectSpace(Vector3.new(0, -1, 0))
			L.md = L.md and (L.md + (want - L.md) * math.min(1, dt * 7)).Unit or want
			local dl = L.md
			if dl.X < 0.02 then dl = Vector3.new(0.02, dl.Y, dl.Z).Unit end
			local down = Vector3.new(0, -1, 0)
			local ax = down:Cross(dl)
			local ang = math.acos(math.clamp(down:Dot(dl), -1, 1))
			pcall(function() m.Transform = ax.Magnitude > 1e-4 and CFrame.fromAxisAngle(ax.Unit, ang) or CFrame.new() end)
		end
	end
	local function stepItems(L, dt)
		local keep = {}
		for _, it in ipairs(L.items) do
			it.t += dt
			if it.ring then
				local k = math.clamp(it.t / it.life, 0, 1)
				local alive = it.t < it.life
				local n = #it.ring
				local r = it.r0 + (it.r1 - it.r0) * (1 - (1 - k) ^ 3)
				local len = 2 * math.pi * r / math.max(n, 1) * 1.08
				for j, p in ipairs(it.ring) do
					if not alive then p:Destroy()
					elseif it.t >= 0 then
						local a = (j / n) * math.pi * 2
						p.Size = Vector3.new(0.28 * (1 - k * 0.6), it.thick, len)
						p.CFrame = CFrame.new(it.c + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)) * CFrame.Angles(0, -a, 0)
						p.Transparency = it.tr0 + (1 - it.tr0) * k
					end
				end
				if alive then table.insert(keep, it) end
			elseif it.arc then
				local k = math.clamp(it.t / it.life, 0, 1)
				local alive = it.t < it.life
				local n = #it.arc
				local r = it.r0 + (it.r1 - it.r0) * (1 - (1 - k) ^ 3)
				local len = it.span * r / math.max(n, 1) * 1.1
				for j, p in ipairs(it.arc) do
					if not alive then p:Destroy()
					else
						local u = (j - 0.5) / n - 0.5                 -- -0,5 … 0,5 le long de l'arc
						local a = it.a + u * it.span
						local w = 1 - (2 * u) ^ 2                    -- plus épais au milieu (forme de croissant)
						p.Size = Vector3.new(0.34 * w * (1 - k * 0.6) + 0.03, 0.1 + 0.25 * w, len)
						p.CFrame = CFrame.new(it.c + Vector3.new(math.cos(a) * r, it.y, math.sin(a) * r)) * CFrame.Angles(0, -a, 0)
						p.Transparency = math.clamp(k * k + (1 - w) * 0.4, 0, 1)
					end
				end
				if alive then table.insert(keep, it) end
			elseif it.p and it.p.Parent and it.fn then
				if it.t >= it.life then it.p:Destroy() else it.fn(it) table.insert(keep, it) end
			elseif it.p and it.p.Parent then
				local k = it.t / it.life
				if k >= 1 then it.p:Destroy()
				else
					if it.vel then
						it.pos += it.vel * dt
						if it.grav then it.vel += it.grav * dt end
					end
					if it.spin and it.rot then it.rot = it.rot * CFrame.Angles(it.spin * dt, it.spin * dt * 0.7, 0) end
					local e = it.pop and math.sin(k * math.pi) or (1 - (1 - k) ^ 2)
					it.p.Size = it.pop and it.s0 * math.max(0.05, e) or it.s0:Lerp(it.s1, e)
					it.p.CFrame = CFrame.new(it.pos) * (it.rot or CFrame.new())
					it.p.Transparency = it.pop and (it.tr0 + (it.tr1 - it.tr0) * k) or (it.tr0 + (it.tr1 - it.tr0) * k)
					table.insert(keep, it)
				end
			end
		end
		L.items = keep
	end
	-- appelée par la boucle d'effets (fenêtre ouverte) : flèche, « VIEW », et la page si elle est ouverte
	function hammerInfo.step(dt, t)
		local i = hammerInfo.i
		local own = view and view.owned and i and view.owned[i]
		local hb = hammerInfo.hint
		if hb then
			local show = not hammerInfo.hintDone and tab == "Rewards" and not soon.page.Visible and i ~= nil and view ~= nil
				and not own and not page.Visible and not hammerInfo.inView()
			if hb.Visible ~= show then hb.Visible = show end
			if show then hb.Position = UDim2.new(1, -6 + 5 * math.abs(math.sin(t * 3.2)), 0, 26 + 6 + IMG_H / 2) end
		end
		local vh = hammerInfo.viewHint
		if vh then
			vh.Visible = not own and tab == "Rewards"
			if vh.Visible then
				-- cycle de 4 s : apparaît (1,4 s), disparaît (1,4 s), puis 1,2 s invisible ; grossit un peu au passage
				local ph = (t % 4) / 2.8
				local k = ph < 1 and math.sin(math.pi * ph) ^ 2 or 0
				hammerInfo.viewText.TextTransparency = 1 - 0.95 * k
				hammerInfo.viewStroke.Transparency = 1 - 0.7 * k
				hammerInfo.viewText.TextSize = 28 + 4 * k
			end
		end
		local L = live
		if not L or not page.Visible then return end
		local ok, err = pcall(function()
			stepView(L, math.min(dt, 0.1))
			stepItems(L, math.min(dt, 0.1))
		end)
		if not ok then warn("[HammerPage]", err) end
		L.fillAt = (L.fillAt or 0) - dt
		if L.fillAt <= 0 then L.fillAt = 0.5 fill() end
	end
	backB.Activated:Connect(function() sound("Open", 0.25) hammerInfo.close() end)
	buyB.Activated:Connect(function()
		local c = hammerInfo.i and cards[hammerInfo.i]
		if c and c.buy then c.buy() end
	end)
end

-- ════════════════════════════════════════════════════════════════
-- 🔄 MISE À JOUR DE LA FENÊTRE
