-- ════════════════════════════════════════════════════════════════
-- 🔨 [Noel179] PAGE « SHOCKWAVE HAMMER » = UNE VRAIE SCÈNE 3D (clic sur la carte du marteau)
--    La fenêtre du pass s'efface et la caméra part sur une petite scène enneigée posée loin de la map
--    (créée chez TOI seulement, rien n'est répliqué). Ton perso (une copie) y fait le rebond en boucle
--    avec le VRAI marteau et les VRAIS effets du jeu (HammerFX : traînées, lignes de vitesse, onde de choc,
--    rechargé, étincelles dorées, sons), le vrai rendu métal (PBR) et le médaillon numéroté qui se balance.
--    Normal et doré à tour de rôle. Tu ne bouges pas pendant ce temps ; ◀ BACK (ou Échap / B) pour revenir.
--    Purement visuel : rien n'est envoyé au serveur (sauf si tu cliques sur le prix = achat normal).
-- ════════════════════════════════════════════════════════════════
do
	local RED_LO = Color3.fromRGB(200, 20, 36)
	local STAGE = Vector3.new(16000, 1200, 16000)      -- loin de la map (aucune pièce du jeu autour)
	local SR = { on = false }                          -- état de la scène (une seule table : limite des 200 locales)

	-- 🖼️ ce qu'on voit par-dessus la scène : à droite la carte d'infos, en haut à gauche l'édition
	local show = new("Frame", { Name = "HammerShowroom", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Visible = false, ZIndex = 50 }, gui)
	local shade = new("Frame", { Name = "Shade", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(8, 2, 6),
		BorderSizePixel = 0, ZIndex = 50 }, show)
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.82), NumberSequenceKeypoint.new(0.45, 1),
		NumberSequenceKeypoint.new(0.62, 1), NumberSequenceKeypoint.new(1, 0.3) }) }, shade)
	local card = new("Frame", { Name = "Info", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -28, 0.5, 0),
		Size = UDim2.fromOffset(520, 540), BackgroundColor3 = Color3.fromRGB(16, 6, 12), BackgroundTransparency = 0.18,
		ZIndex = 51, Active = true }, show)
	corner(card, 18)
	stroke(card, GOLD, 2.5)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 120, 140)) }, card)
	local cardScale = new("UIScale", {}, card)
	local edBox = new("Frame", { Name = "Edition", Position = UDim2.fromOffset(30, 26), Size = UDim2.fromOffset(620, 80),
		BackgroundTransparency = 1, ZIndex = 51 }, show)
	local edScale = new("UIScale", {}, edBox)
	local edition = label(edBox, { Name = "Edition", Text = "", FontFace = F.Black, TextSize = 40, TextColor3 = WHITE,
		Size = UDim2.new(1, 0, 0, 46), ZIndex = 52 })
	H.tstroke(edition, 3, DARKRED)
	local edSub = label(edBox, { Name = "EditionSub", Text = "", FontFace = F.Semi, TextSize = 22, TextColor3 = Color3.fromRGB(240, 232, 240),
		Position = UDim2.fromOffset(2, 48), Size = UDim2.new(1, 0, 0, 26), ZIndex = 52 })
	H.tstroke(edSub, 1.8)

	local title = label(card, { Text = "SHOCKWAVE HAMMER", FontFace = F.Black, TextSize = 46, Position = UDim2.fromOffset(24, 18),
		Size = UDim2.fromOffset(472, 58), ZIndex = 52, TextScaled = true })
	new("UITextSizeConstraint", { MaxTextSize = 46 }, title)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(GOLD_HI, GOLD) }, title)
	H.tstroke(title, 2.5, DARKRED)
	local tag = new("Frame", { Position = UDim2.fromOffset(26, 84), Size = UDim2.fromOffset(76, 30), BackgroundColor3 = Color3.fromRGB(20, 8, 8),
		ZIndex = 52 }, card)
	corner(tag, 15)
	stroke(tag, GOLD, 2)
	local tagL = label(tag, { Text = "TOOL", TextSize = 20, TextColor3 = GOLD_HI, Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 53 })
	H.tstroke(tagL, 1.4)
	local sub = label(card, { Text = "", FontFace = F.Semi, TextSize = 20, TextColor3 = Color3.fromRGB(230, 215, 225),
		Position = UDim2.fromOffset(112, 84), Size = UDim2.fromOffset(390, 30), ZIndex = 52 })
	local list = new("Frame", { Position = UDim2.fromOffset(24, 130), Size = UDim2.fromOffset(476, 270), BackgroundTransparency = 1, ZIndex = 52 }, card)
	new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	local lines = {}
	for k = 1, 4 do
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, 60), BackgroundTransparency = 1, LayoutOrder = k, ZIndex = 52 }, list)
		local dot = new("Frame", { Position = UDim2.fromOffset(2, 9), Size = UDim2.fromOffset(11, 11), Rotation = 45,
			BackgroundColor3 = k % 2 == 1 and RED_LO or GOLD, BorderSizePixel = 0, ZIndex = 53 }, row)
		corner(dot, 3)
		local l = label(row, { Text = "", FontFace = F.Semi, TextSize = 20, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
			Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -24, 1, 0), ZIndex = 53 })
		H.tstroke(l, 1.2)
		lines[k] = { row = row, l = l }
	end
	local status = label(card, { Text = "", FontFace = F.Black, TextSize = 26, TextColor3 = GOLD_HI, Position = UDim2.fromOffset(24, 404),
		Size = UDim2.fromOffset(476, 34), ZIndex = 52 })
	H.tstroke(status, 2)
	local backB, _, backSlot = H.button3D(card, "◀ BACK", COL.red, UDim2.fromOffset(160, 60), 28)
	backSlot.AnchorPoint = Vector2.new(1, 1)
	backSlot.Position = UDim2.new(1, -20, 1, -18)
	backSlot.ZIndex = 54
	backB.ZIndex = 54
	local buyB, _, buySlot, buyGrad, buyEdge = H.button3D(card, "", COL.green, UDim2.fromOffset(230, 60), 30)
	buySlot.AnchorPoint = Vector2.new(1, 1)
	buySlot.Position = UDim2.new(1, -196, 1, -18)
	buySlot.ZIndex = 54
	buyB.ZIndex = 54
	local buyIcon = H.coinIcon(buyB, UDim2.fromOffset(34, 34), UDim2.new(0.5, -60, 0.5, 0), Vector2.new(0, 0.5), 56)
	local buyL = label(buyB, { Text = "", FontFace = F.Black, TextSize = 30, ZIndex = 56 })
	H.tstroke(buyL, 2)

	local function hcfg()
		local ok, res = pcall(function() return require(ReplicatedStorage:FindFirstChild("HAMMER_CONFIG")) end)
		return ok and type(res) == "table" and res or {}
	end
	local function getFX()
		if SR.FX then return SR.FX end
		local ok, res = pcall(function() return require(ReplicatedStorage:FindFirstChild("HammerFX")) end)
		if ok and type(res) == "table" then SR.FX = res end
		return SR.FX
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

	-- 🔨 le marteau dans la main (même moteur que le vrai outil : Torso → Handle, C1 = GripC1) + les vrais effets
	local function attachHammer(L, gold)
		local FX = getFX()
		if L.hammer then
			if FX then pcall(FX.Detach, L.hammer) end
			L.hammer:Destroy()
			L.hammer = nil
		end
		if L.grip then L.grip:Destroy() L.grip = nil end
		local pf = ReplicatedStorage:FindFirstChild("ShockwaveHammerPreview")
		local src = pf and (pf:FindFirstChild(gold and "Gold" or "Normal") or pf:FindFirstChild("Normal"))
		if not src then return end
		local s = src:Clone()
		local handle = s:FindFirstChild("Handle")
		if not handle then s:Destroy() return end
		local cfg = hcfg()
		local gc = tonumber(cfg.GoldCount) or 150
		local serial = string.format(cfg.SerialFormat or "#%d", gold and 1 or gc + 1)
		for _, d in ipairs(s:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.Massless = L.torso == nil and d == handle, false, false, false, true
			elseif d:IsA("TextLabel") and (d.Name == "Serial" or d.Name == "SerialShine") then
				d.Text = serial
			end
		end
		if L.torso then
			local c1 = s:GetAttribute("GripC1")
			L.grip = new("Motor6D", { Name = "HammerGripLocal", Part0 = L.torso, Part1 = handle, C0 = CFrame.new(),
				C1 = typeof(c1) == "CFrame" and c1 or CFrame.new() }, L.torso)
			s.Parent = L.clone
		else
			s.Parent = L.folder
			L.spin = s
		end
		L.hammer, L.center, L.gold = s, handle:FindFirstChild("HeadCenter"), gold
		if FX then
			pcall(FX.Attach, s, true)
			pcall(FX.SetReady, s, true, true)
		end
		edition.Text = gold and "★ GOLDEN EDITION ★" or "CLASSIC EDITION"
		edition.TextColor3 = gold and GOLD_HI or WHITE
		edSub.Text = gold and ("Only serial numbers #1 to #" .. H.commas(gc) .. "!") or ("Serial numbers #" .. H.commas(gc + 1) .. " and up")
	end

	-- 🏔️ la scène : sol enneigé, guirlande, lumières (chez toi seulement)
	local function buildStage(L)
		local f = new("Folder", { Name = "HammerShowroom" }, workspace)
		L.folder = f
		local floor = new("Part", { Name = "Floor", Anchored = true, CanCollide = false, CanTouch = false, CanQuery = true,
			Shape = Enum.PartType.Cylinder, Size = Vector3.new(4, 46, 46), Color = Color3.fromRGB(236, 243, 252),
			Material = Enum.Material.Snow, CFrame = CFrame.new(STAGE - Vector3.new(0, 2, 0)) * CFrame.Angles(0, 0, math.pi / 2) }, f)
		local rim = new("Part", { Name = "Rim", Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false,
			Shape = Enum.PartType.Cylinder, Size = Vector3.new(3.6, 47.4, 47.4), Color = Color3.fromRGB(150, 18, 32),
			Material = Enum.Material.SmoothPlastic, CFrame = floor.CFrame * CFrame.new(-0.4, 0, 0) }, f)
		rim.CastShadow = false
		local cols = { Color3.fromRGB(255, 70, 80), Color3.fromRGB(255, 210, 90), Color3.fromRGB(80, 230, 130) }
		for k = 1, 24 do
			local a = k / 24 * math.pi * 2
			new("Part", { Name = "Bulb", Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false,
				Shape = Enum.PartType.Ball, Size = Vector3.one * 0.7, Material = Enum.Material.Neon, Color = cols[k % 3 + 1],
				CFrame = CFrame.new(STAGE + Vector3.new(math.cos(a) * 23.1, 0.05, math.sin(a) * 23.1)) }, f)
		end
		local key = new("Part", { Name = "Light", Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false,
			Transparency = 1, Size = Vector3.one, CFrame = CFrame.lookAt(STAGE + Vector3.new(9, 14, -14), STAGE + Vector3.new(0, 3, 0)) }, f)
		new("SpotLight", { Brightness = 3, Range = 40, Angle = 70, Color = Color3.fromRGB(255, 240, 225), Shadows = true }, key)
		local fill = new("Part", { Name = "Fill", Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false,
			Transparency = 1, Size = Vector3.one, CFrame = CFrame.new(STAGE + Vector3.new(-8, 9, 10)) }, f)
		new("PointLight", { Brightness = 1.6, Range = 26, Color = Color3.fromRGB(255, 120, 130) }, fill)
	end

	-- 🧍 copie de TON perso + le marteau
	local function stopLive()
		local L = SR.live
		if not L then return end
		SR.live = nil
		L.alive = false
		local FX = getFX()
		if FX and L.hammer then pcall(FX.Detach, L.hammer) end
		for _, c in ipairs(L.conns) do c:Disconnect() end
		for _, t in pairs(L.tracks) do pcall(function() t:Stop(0) end) end
		if L.folder then L.folder:Destroy() end
	end
	local function buildLive()
		stopLive()
		local L = { alive = true, tracks = {}, conns = {}, t = 0, cyc = 0, round = 0, gold = false }
		SR.live = L
		buildStage(L)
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
		local root = clone and clone:FindFirstChild("HumanoidRootPart")
		local hum = clone and clone:FindFirstChildOfClass("Humanoid")
		if clone and (not root or not hum) then clone:Destroy() clone = nil end
		if clone then
			clone.Name = "HammerShowroomDummy"
			for _, d in ipairs(clone:GetDescendants()) do
				if d:IsA("LuaSourceContainer") or d:IsA("Tool") or d:IsA("Sound") or d:IsA("ForceField") or d:IsA("BillboardGui")
					or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Constraint") or d:IsA("Highlight")
					or d.Name == "HammerGripLocal" or d.Name == "HammerGrip" or d.Name == "RightGrip" or d.Name == "HammerBounce"
					or d.Name:sub(1, 3) == "FX_" then
					pcall(function() d:Destroy() end)
				end
			end
			for _, d in ipairs(clone:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = d == root, false, false, false
				end
			end
			pcall(function()
				hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
				hum.BreakJointsOnDeath = false
				hum.EvaluateStateMachine = false
			end)
			if not hum:FindFirstChildOfClass("Animator") then new("Animator", {}, hum) end
			local hip = root.Size.Y / 2 + math.max(hum.HipHeight, hum.RigType == Enum.HumanoidRigType.R6 and 2 or 0)
			L.base = CFrame.new(STAGE + Vector3.new(0, hip, 0)) * CFrame.Angles(0, math.rad(-20), 0)
			clone:PivotTo(L.base)
			root.CFrame = L.base
			clone.Parent = L.folder
			L.clone, L.root, L.hum = clone, root, hum
			L.torso = clone:FindFirstChild("Torso") or clone:FindFirstChild("UpperTorso")
			local an = hum:FindFirstChildOfClass("Animator")
			for _, k in ipairs({ "Idle", "Air", "Bounce" }) do
				local id = animId(k)
				if id and an then
					local ok, tr = pcall(function() return an:LoadAnimation(new("Animation", { AnimationId = id })) end)
					if ok and tr then
						tr.Priority = ({ Idle = Enum.AnimationPriority.Action, Air = Enum.AnimationPriority.Action2,
							Bounce = Enum.AnimationPriority.Action4 })[k]
						tr.Looped = k ~= "Bounce"
						L.tracks[k] = tr
						-- 🔊 les sons posés sur les repères de l'animation (comme le vrai marteau)
						for marker, snd in pairs((hcfg().MarkerSounds or {})[k] or {}) do
							table.insert(L.conns, tr:GetMarkerReachedSignal(marker):Connect(function()
								local FX = getFX()
								local h = L.hammer and L.hammer:FindFirstChild("Handle")
								if FX and h and L.alive then pcall(FX.Sound, snd, h) end
							end))
						end
					end
				end
			end
			if L.tracks.Idle then L.tracks.Idle:Play(0.1) end
		end
		attachHammer(L, false)
		if L.spin then
			L.spin:PivotTo(CFrame.new(STAGE + Vector3.new(0, 4.5, 0)))
		end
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
	end

	-- 🎬 une boucle de 3,4 s : repos, puis le rebond complet (vrai minutage du jeu, vrais effets)
	local CYC, START = 3.4, 0.6
	local function hopY(bt)
		if bt < 0.2 or bt > 1.75 then return 0 end
		if bt < 0.8 then local u = (bt - 0.5) / 0.3 return math.max(0, 2.4 * (1 - u * u)) end
		local u = (bt - 1.275) / 0.475
		return math.max(0, 8 * (1 - u * u))
	end
	local function stepLive(L, dt)
		local FX = getFX()
		L.t += dt
		local prev = L.cyc
		L.cyc += dt
		if L.cyc >= CYC then
			L.cyc -= CYC
			prev = -1
			L.round += 1
			if L.round % 2 == 0 then attachHammer(L, not L.gold) end   -- normal et doré à tour de rôle
		end
		local bt, pb = L.cyc - START, prev - START
		local function crossed(x) return pb < x and bt >= x end
		local h = L.hammer
		if L.root then
			if crossed(0) then
				if L.tracks.Bounce then L.tracks.Bounce:Play(0.05) end
				if FX and h then
					pcall(FX.SetReady, h, false)
					pcall(FX.Swing, h, true)
					pcall(FX.SpeedLines, h, 1.05)
				end
			end
			if crossed(0.8) and FX and h and L.center then
				local c = L.center.WorldPosition
				pcall(FX.Splash, h, Vector3.new(c.X, STAGE.Y, c.Z), Vector3.yAxis, true, false)
				pcall(FX.Flying, h, 1.6)
			end
			if crossed(1.12) and L.tracks.Air then L.tracks.Air:Play(0.15) end
			if crossed(1.75) then
				if L.tracks.Air then L.tracks.Air:Stop(0.2) end
				local hd = h and h:FindFirstChild("Handle")
				if FX and hd then pcall(FX.Sound, "Land", hd) end
			end
			if crossed(2.4) and FX and h then
				pcall(FX.SetReady, h, true)
				local hd = h:FindFirstChild("Handle")
				if hd then pcall(FX.Sound, "Ready", hd) end
			end
			L.root.CFrame = L.base + Vector3.new(0, hopY(bt), 0)
		elseif L.spin then
			L.spin:PivotTo(CFrame.new(STAGE + Vector3.new(0, 4.5, 0)) * CFrame.Angles(0, L.t * 0.9, math.rad(18)))
		end
		-- 🎥 caméra : tourne doucement autour de toi ; le perso est décalé à gauche (la carte d'infos est à droite)
		local cam = workspace.CurrentCamera
		if not cam then return end
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = 40
		cam:SetAttribute("KeepScriptable", true)   -- [Noel179] le gardien de caméra (WeaponDeathWatchdog) ne remet plus Custom : plus de clignotement
		local s = uiScale.Scale
		cardScale.Scale, edScale.Scale = s, s
		local look = STAGE + Vector3.new(0, 4.2 + (L.root and hopY(bt) * 0.45 or 0), 0)
		local dist = 21
		local a = math.rad(28) + math.sin(L.t * 0.32) * math.rad(24)
		local pos = look + Vector3.new(math.sin(a) * dist, 2.6, -math.cos(a) * dist)
		local cf = CFrame.lookAt(pos, look)
		local vs = cam.ViewportSize
		if vs.X > 10 and vs.Y > 10 then
			local cardW = card.AbsoluteSize.X + 28
			local freeMid = (vs.X - cardW) / 2 / vs.X                    -- milieu de la place libre à gauche (0..1)
			local halfW = dist * math.tan(math.rad(cam.FieldOfView) / 2) * vs.X / vs.Y
			local shift = math.clamp(0.5 - freeMid, 0, 0.35) * 2 * halfW
			cf = cf + cf.RightVector * shift
		end
		cam.CFrame = cf
	end

	-- 🌫️ pendant la scène : la fenêtre, le fond sombre et le flou sont coupés, tu ne bouges plus
	local function setScene(on)
		if on == SR.on then return end
		SR.on = on
		local cam = workspace.CurrentCamera
		if on then
			SR.cam = cam and { type = cam.CameraType, fov = cam.FieldOfView, subject = cam.CameraSubject } or nil
			SR.fx = {}
			for _, holder in ipairs({ cam, game:GetService("Lighting") }) do
				for _, e in ipairs(holder and holder:GetChildren() or {}) do
					if (e:IsA("BlurEffect") or e:IsA("DepthOfFieldEffect")) and e.Enabled then
						e.Enabled = false
						table.insert(SR.fx, e)
					end
				end
			end
			root.Visible, dim.Visible = false, false
			-- l'outil en main est rangé dans le sac (PAS retiré) : un clic dans la scène ne doit pas lancer un vrai rebond / tir
			SR.unequipped = nil
			pcall(function()
				local c = player.Character
				local h = c and c:FindFirstChildOfClass("Humanoid")
				local t = c and c:FindFirstChildOfClass("Tool")
				if h and t then SR.unequipped = t h:UnequipTools() end
			end)
			-- réapparition pendant l'aperçu : on ferme la scène (caméra et contrôles rendus)
			SR.respawn = player.CharacterAdded:Connect(function() task.defer(hammerInfo.close) end)
			pcall(function()
				SR.controls = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls()
				SR.controls:Disable()
			end)
			SVC.RunService:BindToRenderStep("HammerShowroom", Enum.RenderPriority.Camera.Value + 1, function(dt)
				local L = SR.live
				if not L or not show.Visible then return end
				local ok, err = pcall(stepLive, L, math.min(dt, 0.1))
				if not ok then warn("[HammerShowroom]", err) end
			end)
		else
			pcall(function() SVC.RunService:UnbindFromRenderStep("HammerShowroom") end)
			if cam then cam:SetAttribute("KeepScriptable", nil) end
			for _, e in ipairs(SR.fx or {}) do pcall(function() e.Enabled = true end) end
			SR.fx = nil
			if SR.controls then pcall(function() SR.controls:Enable() end) SR.controls = nil end
			if cam and SR.cam then
				pcall(function()
					cam.CameraType = SR.cam.type == Enum.CameraType.Scriptable and Enum.CameraType.Custom or SR.cam.type
					cam.FieldOfView = SR.cam.fov
					local c = player.Character
					local hum = c and c:FindFirstChildOfClass("Humanoid")
					cam.CameraSubject = hum or SR.cam.subject
				end)
			end
			SR.cam = nil
			if SR.respawn then SR.respawn:Disconnect() SR.respawn = nil end
			-- l'outil qu'on avait rangé revient en main (s'il est toujours dans le sac)
			local t = SR.unequipped
			SR.unequipped = nil
			if t then
				pcall(function()
					local c = player.Character
					local h = c and c:FindFirstChildOfClass("Humanoid")
					local bp = player:FindFirstChildOfClass("Backpack")
					if h and h.Health > 0 and bp and t.Parent == bp then h:EquipTool(t) end
				end)
			end
			root.Visible, dim.Visible = true, true
		end
	end

	function hammerInfo.open()
		if not hammerInfo.i or show.Visible then return end
		sound("Open", 0.35)
		fill()
		show.Visible = true
		hammerInfo.hintDone = true
		local ok, err = pcall(buildLive)
		if not ok then warn("[HammerShowroom]", err) end
		setScene(true)
		padSelect(backB)
	end
	function hammerInfo.close()
		if not show.Visible then return end
		show.Visible = false
		stopLive()
		setScene(false)
		local c = hammerInfo.i and cards[hammerInfo.i]
		if isOpen and c then padSelect(c.info) end
	end
	function hammerInfo.visible() return show.Visible end

	-- appelée par la boucle d'effets (fenêtre ouverte) : flèche, « VIEW », et les infos de la scène
	function hammerInfo.step(dt, t)
		local i = hammerInfo.i
		local own = view and view.owned and i and view.owned[i]
		local hb = hammerInfo.hint
		if hb then
			local show_ = not hammerInfo.hintDone and tab == "Rewards" and not soon.page.Visible and i ~= nil and view ~= nil
				and not own and not show.Visible and not hammerInfo.inView()
			if hb.Visible ~= show_ then hb.Visible = show_ end
			if show_ then hb.Position = UDim2.new(1, -6 + 5 * math.abs(math.sin(t * 3.2)), 0, 26 + 6 + IMG_H / 2) end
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
		if not show.Visible then return end
		SR.fillAt = (SR.fillAt or 0) - dt
		if SR.fillAt <= 0 then SR.fillAt = 0.5 fill() end
	end
	backB.Activated:Connect(function() sound("Open", 0.25) hammerInfo.close() end)
	buyB.Activated:Connect(function()
		local c = hammerInfo.i and cards[hammerInfo.i]
		if c and c.buy then c.buy() end
	end)
end

-- ════════════════════════════════════════════════════════════════
-- 🔄 MISE À JOUR DE LA FENÊTRE
