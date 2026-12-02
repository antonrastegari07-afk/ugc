
--════════════════════════════════════════════════════════════════════════════
-- 🎬 BLOC 19 — REPLAYS ANTI-TRICHE   [BanReplay v1]
--   📼 Sauvegardés : les preuves vidéo (ban / privation d'UGC / sauvegarde manuelle)
--   🔴 En cours    : joueurs enregistrés en ce moment (💾 sauver · ⏹ arrêter)
--   ➕ Enregistrer : lancer l'enregistrement d'un suspect de CE serveur
--   Le lecteur tourne UNIQUEMENT chez toi : clone local, aucun autre joueur ne voit rien.
--════════════════════════════════════════════════════════════════════════════
;(function()
	local RED = Color3.fromRGB(235, 80, 90)
	local S = { tab = "saved", data = nil, loading = false, err = nil, shown = 25 }
	local screen
	local function call(action, arg)
		local f = ReplicatedStorage:FindFirstChild("AdminBanReplay")
		if not f then return nil, "Script serveur BanReplay absent." end
		local ok, res = pcall(function() return f:InvokeServer(action, arg) end)
		if not ok then return nil, tostring(res) end
		if type(res) ~= "table" or not res.ok then return nil, (type(res) == "table" and res.msg) or "réponse invalide" end
		return res
	end
	local function ago(t)
		local a = os.time() - (tonumber(t) or 0)
		if a < 3600 then return math.max(1, math.floor(a / 60)) .. " min" end
		if a < 86400 then return math.floor(a / 3600) .. " h" end
		return math.floor(a / 86400) .. " j"
	end
	local function row(parent, order, uid, title, sub, btnText, btnColor, onBtn)
		local h = IS_MOBILE and 46 or 54
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, 0, 0, h)
		f.BackgroundColor3 = C.BG_DARK
		f.BorderSizePixel = 0
		f.LayoutOrder = order
		f.ZIndex = 11
		f.Parent = parent
		corner(f, 9) ; stroke(f, C.BORDER_SUBTLE, 1)
		local av = Instance.new("ImageLabel")
		local a = h - 10
		av.Size = UDim2.new(0, a, 0, a)
		av.Position = UDim2.new(0, 5, 0.5, 0)
		av.AnchorPoint = Vector2.new(0, 0.5)
		av.BackgroundColor3 = C.BG_ITEM
		av.BorderSizePixel = 0
		av.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(tonumber(uid) or 1) .. "&w=60&h=60"
		av.ZIndex = 12
		av.Parent = f
		corner(av, a)
		local x = a + 14
		local bw = IS_MOBILE and 80 or 110
		label(f, { text = title, size = UDim2.new(1, -x - bw - 12, 0, IS_MOBILE and 18 or 22), position = UDim2.new(0, x, 0, 4),
			xAlign = Enum.TextXAlignment.Left, color = C.TEXT_WHITE, textSize = IS_MOBILE and 12 or 15, truncate = true, zIndex = 12 })
		label(f, { text = sub, size = UDim2.new(1, -x - bw - 12, 0, 14), position = UDim2.new(0, x, 0, IS_MOBILE and 25 or 30),
			xAlign = Enum.TextXAlignment.Left, color = C.TEXT_GREY, textSize = IS_MOBILE and 9 or 11, truncate = true, zIndex = 12 })
		if btnText then
			local bc = Instance.new("Frame")
			bc.AnchorPoint = Vector2.new(1, 0.5)
			bc.Position = UDim2.new(1, -6, 0.5, 0)
			bc.Size = UDim2.new(0, bw, 0, h - 14)
			bc.BackgroundTransparency = 1
			bc.ZIndex = 12
			bc.Parent = f
			local b = actionButton(bc, { color = btnColor or C.TURQUOISE_DARK, strokeColor = C.BORDER_BRIGHT, text = btnText,
				textSize = IS_MOBILE and 11 or 13, radius = 8, zIndex = 13 })
			b.MouseButton1Click:Connect(onBtn)
		end
		return f
	end
	local function note(parent, order, text, col)
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, 0, 0, IS_MOBILE and 54 or 62)
		f.BackgroundColor3 = C.BG_DARK
		f.BorderSizePixel = 0
		f.LayoutOrder = order
		f.ZIndex = 11
		f.Parent = parent
		corner(f, 9)
		label(f, { text = text, size = UDim2.new(1, -16, 1, 0), position = UDim2.new(0, 8, 0, 0), color = col or C.TEXT_GREY,
			textSize = IS_MOBILE and 11 or 13, wrapped = true, zIndex = 12 })
	end
	local function load()
		if S.loading then return end
		S.loading = true
		task.spawn(function()
			local res, err = call("list")
			S.loading = false
			if res then S.data, S.err = res, nil else S.err = err end
			if currentScreen == "replays" and window.Visible then screen(false) end
		end)
	end

	------------------------------------------------------------------ ▶ LECTEUR
	local watching = false
	local function watch(key)
		if watching then return end
		watching = true
		toast("⏳ Chargement du replay…", true)
		local res, err = call("get", key)
		if not res then watching = false ; toast("⚠️ " .. tostring(err), false) ; return end
		local D = res.data
		local frames, strings, events = D.frames or {}, D.strings or {}, D.events or {}
		if #frames < 2 then watching = false ; toast("Replay vide", false) ; return end
		window.Visible = false
		local cam = workspace.CurrentCamera
		local oldType, oldCF, oldFov = cam.CameraType, cam.CFrame, cam.FieldOfView
		cam.CameraType = Enum.CameraType.Scriptable
		local folder = Instance.new("Folder")
		folder.Name = "AdminReplayViewer(local)"
		folder.Parent = workspace
		local conns = {}
		local T0, T1 = frames[1].t, frames[#frames].t
		local playT, speed, playing, camMode = T0, 1, true, "follow"
		local orbitYaw, orbitPitch, orbitDist = 0, math.rad(-15), 14
		local hasCam = D.camSeen == true

		-- 🧍 corps : avatar du joueur (cloné localement) ; sinon une silhouette simple
		local rig, hrp, animator
		local tracks = {}
		local function makeBox()
			local m = Instance.new("Model")
			local p = Instance.new("Part")
			p.Name = "HumanoidRootPart" ; p.Size = Vector3.new(2, 5, 1) ; p.Anchored = true ; p.CanCollide = false
			p.CanQuery = false ; p.CanTouch = false ; p.Color = RED ; p.Material = Enum.Material.Neon ; p.Transparency = 0.3
			p.Parent = m
			m.PrimaryPart = p
			m.Parent = folder
			return m, p
		end
		rig, hrp = makeBox()
		task.spawn(function()
			local r = call("rig", D.uid)
			local src = r and r.name and playerGui:WaitForChild(r.name, 10)
			if not src or not watching then return end
			local ok, clone = pcall(function() return src:Clone() end)
			if not ok or not clone then return end
			for _, d in ipairs(clone:GetDescendants()) do
				if d:IsA("BasePart") then d.CanCollide = false ; d.CanQuery = false ; d.CanTouch = false ; d.Anchored = false end
			end
			local nh = clone:FindFirstChild("HumanoidRootPart")
			local hum = clone:FindFirstChildOfClass("Humanoid")
			if not nh or not hum then clone:Destroy() return end
			nh.Anchored = true
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			clone.Parent = folder
			animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
			rig:Destroy()
			rig, hrp = clone, nh
		end)

		-- étiquette au-dessus : outil + PV
		local tag = Instance.new("BillboardGui")
		tag.Size = UDim2.fromOffset(220, 46) ; tag.StudsOffset = Vector3.new(0, 3.6, 0) ; tag.AlwaysOnTop = true
		tag.Parent = folder
		local tagL = Instance.new("TextLabel")
		tagL.Size = UDim2.fromScale(1, 1) ; tagL.BackgroundTransparency = 1 ; tagL.Font = FONT ; tagL.TextScaled = true
		tagL.TextColor3 = Color3.new(1, 1, 1) ; tagL.TextStrokeTransparency = 0.3 ; tagL.Parent = tag

		-- 👥 joueurs proches : boules transparentes + nom
		local ghosts = {}
		local function ghost(i)
			local g = ghosts[i]
			if g then return g end
			local p = Instance.new("Part")
			p.Shape = Enum.PartType.Ball ; p.Size = Vector3.new(3, 3, 3) ; p.Anchored = true ; p.CanCollide = false
			p.CanQuery = false ; p.CanTouch = false ; p.Transparency = 0.55 ; p.Color = Color3.fromRGB(90, 170, 255)
			p.Material = Enum.Material.Neon ; p.Parent = folder
			local b = Instance.new("BillboardGui") ; b.Size = UDim2.fromOffset(140, 24) ; b.StudsOffset = Vector3.new(0, 2.6, 0)
			b.AlwaysOnTop = true ; b.Parent = p
			local l = Instance.new("TextLabel") ; l.Size = UDim2.fromScale(1, 1) ; l.BackgroundTransparency = 1 ; l.Font = FONT
			l.TextScaled = true ; l.TextColor3 = Color3.fromRGB(180, 220, 255) ; l.TextStrokeTransparency = 0.4 ; l.Parent = b
			g = { part = p, label = l }
			ghosts[i] = g
			return g
		end

		-- 🎛️ interface
		local gui = Instance.new("ScreenGui")
		gui.Name = "AdminReplayUI" ; gui.ResetOnSpawn = false ; gui.IgnoreGuiInset = true ; gui.DisplayOrder = 1000
		gui.Parent = playerGui
		local barH = IS_MOBILE and 86 or 96
		local bar = Instance.new("Frame")
		bar.AnchorPoint = Vector2.new(0.5, 1) ; bar.Position = UDim2.new(0.5, 0, 1, -8)
		bar.Size = UDim2.new(0.96, 0, 0, barH) ; bar.BackgroundColor3 = C.BG_DARK ; bar.BackgroundTransparency = 0.1
		bar.BorderSizePixel = 0 ; bar.Parent = gui
		corner(bar, 12) ; stroke(bar, RED, 1)
		local title = Instance.new("TextLabel")
		title.BackgroundTransparency = 1 ; title.Font = FONT ; title.TextColor3 = C.TEXT_WHITE ; title.TextXAlignment = Enum.TextXAlignment.Left
		title.TextSize = IS_MOBILE and 12 or 15 ; title.Size = UDim2.new(1, -20, 0, 18) ; title.Position = UDim2.new(0, 10, 0, 4)
		title.Text = string.format("🎬 %s (@%s) · %s · %s", tostring(D.dname or D.name), tostring(D.name), os.date("%d/%m %H:%M", D.at or 0), tostring(D.reason))
		title.TextTruncate = Enum.TextTruncate.AtEnd ; title.Parent = bar
		local evText = Instance.new("TextLabel")
		evText.BackgroundTransparency = 1 ; evText.Font = FONT ; evText.TextColor3 = Color3.fromRGB(255, 200, 90)
		evText.TextXAlignment = Enum.TextXAlignment.Left ; evText.TextSize = IS_MOBILE and 10 or 12
		evText.Size = UDim2.new(1, -20, 0, 14) ; evText.Position = UDim2.new(0, 10, 0, 22) ; evText.TextTruncate = Enum.TextTruncate.AtEnd
		evText.Text = "" ; evText.Parent = bar
		-- barre de temps + marqueurs
		local track = Instance.new("TextButton")
		track.Text = "" ; track.AutoButtonColor = false ; track.BackgroundColor3 = C.BG_LIGHT ; track.BorderSizePixel = 0
		track.Size = UDim2.new(1, -20, 0, 10) ; track.Position = UDim2.new(0, 10, 0, 42) ; track.Parent = bar
		corner(track, 5)
		local fill = Instance.new("Frame")
		fill.BackgroundColor3 = RED ; fill.BorderSizePixel = 0 ; fill.Size = UDim2.fromScale(0, 1) ; fill.Parent = track
		corner(fill, 5)
		local EVC = { detection = Color3.fromRGB(255, 170, 60), signal = Color3.fromRGB(150, 150, 150),
			warning = Color3.fromRGB(255, 70, 70), ban = Color3.new(1, 1, 1), admin = Color3.fromRGB(120, 200, 255) }
		for _, e in ipairs(events) do
			local t = tonumber(e.t)
			if t and t >= T0 and t <= T1 then
				local m = Instance.new("TextButton")
				m.Text = "" ; m.AutoButtonColor = false ; m.BorderSizePixel = 0
				m.BackgroundColor3 = EVC[e.k] or Color3.new(1, 1, 1)
				m.AnchorPoint = Vector2.new(0.5, 0.5) ; m.Size = UDim2.fromOffset(e.k == "signal" and 3 or 5, 16)
				m.Position = UDim2.new((t - T0) / math.max(T1 - T0, 0.01), 0, 0.5, 0) ; m.ZIndex = 3 ; m.Parent = track
				m.MouseButton1Click:Connect(function() playT = math.max(T0, t - 3) end)
			end
		end
		local function seekFromX(x)
			local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
			playT = T0 + rel * (T1 - T0)
		end
		local dragging = false
		track.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true ; seekFromX(input.Position.X)
			end
		end)
		table.insert(conns, UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				seekFromX(input.Position.X)
			end
		end))
		table.insert(conns, UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
		end))
		-- boutons
		local btnRow = Instance.new("Frame")
		btnRow.BackgroundTransparency = 1 ; btnRow.Size = UDim2.new(1, -20, 0, IS_MOBILE and 26 or 30)
		btnRow.Position = UDim2.new(0, 10, 1, IS_MOBILE and -30 or -36) ; btnRow.Parent = bar
		local bl = Instance.new("UIListLayout") ; bl.FillDirection = Enum.FillDirection.Horizontal ; bl.Padding = UDim.new(0, 6)
		bl.VerticalAlignment = Enum.VerticalAlignment.Center ; bl.Parent = btnRow
		local function btn(text, w, onClick)
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(0, w, 1, 0) ; b.BackgroundColor3 = C.BG_MEDIUM ; b.BorderSizePixel = 0 ; b.Font = FONT
			b.TextColor3 = C.TEXT_WHITE ; b.TextSize = IS_MOBILE and 11 or 13 ; b.Text = text ; b.Parent = btnRow
			corner(b, 7)
			b.MouseButton1Click:Connect(function() onClick(b) end)
			return b
		end
		local SPEEDS = { 0.25, 0.5, 1, 2, 4 }
		local timeL
		btn("⏪ 5s", IS_MOBILE and 46 or 56, function() playT = math.max(T0, playT - 5) end)
		local pb = btn("⏸", IS_MOBILE and 36 or 44, function(b) playing = not playing ; b.Text = playing and "⏸" or "▶" end)
		btn("⏩ 5s", IS_MOBILE and 46 or 56, function() playT = math.min(T1, playT + 5) end)
		btn("1 img", IS_MOBILE and 42 or 52, function()
			playing = false ; pb.Text = "▶"
			playT = math.min(T1, playT + 1 / (D.hz or 10))
		end)
		btn("x1", IS_MOBILE and 40 or 48, function(b)
			local i = table.find(SPEEDS, speed) or 3
			speed = SPEEDS[i % #SPEEDS + 1]
			b.Text = "x" .. speed
		end)
		local CAMS = hasCam and { "follow", "pov", "free" } or { "follow", "free" }
		local CAM_LABEL = { follow = "🎥 Suivie", pov = "👁️ Sa vue", free = "🕹️ Libre" }
		btn(CAM_LABEL.follow, IS_MOBILE and 72 or 90, function(b)
			local i = table.find(CAMS, camMode) or 1
			camMode = CAMS[i % #CAMS + 1]
			b.Text = CAM_LABEL[camMode]
		end)
		timeL = Instance.new("TextLabel")
		timeL.Size = UDim2.new(0, IS_MOBILE and 80 or 110, 1, 0) ; timeL.BackgroundTransparency = 1 ; timeL.Font = FONT
		timeL.TextColor3 = C.TEXT_GREY ; timeL.TextSize = IS_MOBILE and 10 or 12 ; timeL.Parent = btnRow
		local exitB
		local function close()
			if not watching then return end
			watching = false
			for _, c in ipairs(conns) do c:Disconnect() end
			pcall(function() RunService:UnbindFromRenderStep("AdminReplayView") end)
			for _, tr in pairs(tracks) do pcall(function() tr:Stop(0) end) end
			folder:Destroy()
			gui:Destroy()
			cam.CameraType = oldType ; cam.CFrame = oldCF ; cam.FieldOfView = oldFov
			window.Visible = true
		end
		exitB = btn("✕ Quitter", IS_MOBILE and 70 or 86, close)
		exitB.BackgroundColor3 = C.RED_DARK
		if not hasCam then
			local n = Instance.new("TextLabel")
			n.Size = UDim2.new(0, 220, 1, 0) ; n.BackgroundTransparency = 1 ; n.Font = FONT ; n.TextSize = IS_MOBILE and 9 or 11
			n.TextColor3 = Color3.fromRGB(255, 170, 60) ; n.Text = "⚠️ caméra du joueur jamais reçue (coupée ?)" ; n.Parent = btnRow
		end

		-- caméra libre : glisser pour tourner, molette pour zoomer
		table.insert(conns, UserInputService.InputChanged:Connect(function(input, gp)
			if camMode ~= "free" or dragging then return end
			if input.UserInputType == Enum.UserInputType.MouseWheel then
				orbitDist = math.clamp(orbitDist - input.Position.Z * 2, 4, 80)
			elseif (input.UserInputType == Enum.UserInputType.MouseMovement and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
				or (input.UserInputType == Enum.UserInputType.Touch and not gp) then
				orbitYaw -= input.Delta.X * 0.01
				orbitPitch = math.clamp(orbitPitch - input.Delta.Y * 0.01, math.rad(-80), math.rad(80))
			end
		end))

		-- 🔁 lecture
		local idx = 1
		local function frameAt(t)
			if frames[idx] and frames[idx].t > t then idx = 1 end
			while frames[idx + 1] and frames[idx + 1].t <= t do idx += 1 end
			return frames[idx], frames[idx + 1] or frames[idx]
		end
		local function cfOf(p)
			return CFrame.new(p[1], p[2], p[3]) * CFrame.fromOrientation(p[4], p[5], p[6])
		end
		local animCache = {}
		local function applyAnims(f, t)
			if not animator then return end
			local want = {}
			for _, a in ipairs(f.a or {}) do
				local id = strings[a[1]]
				if id then
					want[id] = true
					local tr = tracks[id]
					if not tr and not animCache[id] then
						animCache[id] = true
						local anim = Instance.new("Animation") ; anim.AnimationId = id
						local ok, loaded = pcall(function() return animator:LoadAnimation(anim) end)
						if ok and loaded then tracks[id] = loaded ; tr = loaded end
					end
					if tr then
						if not tr.IsPlaying then tr:Play(0, a[4] or 1, 0) end
						tr:AdjustSpeed(0)
						tr:AdjustWeight(a[4] or 1, 0)
						local len = tr.Length
						local tp = (a[2] or 0) + (t - f.t) * (a[3] or 1)
						if len and len > 0 then tp = tp % len end
						pcall(function() tr.TimePosition = tp end)
					end
				end
			end
			for id, tr in pairs(tracks) do
				if not want[id] and tr.IsPlaying then tr:Stop(0.1) end
			end
		end
		local lastNear = nil
		RunService:BindToRenderStep("AdminReplayView", Enum.RenderPriority.Camera.Value + 1, function(dt)
			if not watching then return end
			if playing then
				playT += dt * speed
				if playT >= T1 then playT = T1 ; playing = false ; pb.Text = "▶" end
			end
			local a, b = frameAt(playT)
			local alpha = (b.t > a.t) and math.clamp((playT - a.t) / (b.t - a.t), 0, 1) or 0
			local body
			if a.p then
				body = b.p and cfOf(a.p):Lerp(cfOf(b.p), alpha) or cfOf(a.p)
				if hrp and hrp.Parent then
					if rig.PrimaryPart then rig:PivotTo(body) else hrp.CFrame = body end
				end
				applyAnims(a, playT)
			end
			tag.Adornee = hrp
			local tool = strings[a.o or 0]
			tagL.Text = string.format("%s%s  ❤️ %s", tool and ("🔫 " .. tool .. "  ") or "", (a.s == 5 and "🪂 " or ""), tostring(a.h or "?"))
			-- joueurs proches (2 / s : on garde la dernière position connue)
			local near = a.n or lastNear
			if a.n then lastNear = a.n end
			for i = 1, 6 do
				local e = near and near[i]
				local g = (e or ghosts[i]) and ghost(i)
				if g then
					if e then
						g.part.Transparency = 0.55
						g.part.Position = Vector3.new(e[3], e[4], e[5])
						g.label.Text = tostring(strings[e[2]] or e[1])
					else
						g.part.Transparency = 1 ; g.label.Text = ""
					end
				end
			end
			-- caméra
			if camMode == "pov" and a.c then
				local c1 = CFrame.new(a.c[1], a.c[2], a.c[3]) * CFrame.fromOrientation(a.c[4], a.c[5], a.c[6])
				local c2 = b.c and (CFrame.new(b.c[1], b.c[2], b.c[3]) * CFrame.fromOrientation(b.c[4], b.c[5], b.c[6])) or c1
				cam.CFrame = c1:Lerp(c2, alpha)
				cam.FieldOfView = a.c[7] or 70
			elseif body then
				cam.FieldOfView = 70
				if camMode == "free" then
					local rot = CFrame.Angles(0, orbitYaw, 0) * CFrame.Angles(orbitPitch, 0, 0)
					cam.CFrame = CFrame.new(body.Position + rot:VectorToWorldSpace(Vector3.new(0, 0, orbitDist)), body.Position)
				else
					local look = body.LookVector
					local flat = Vector3.new(look.X, 0, look.Z)
					flat = flat.Magnitude > 0.01 and flat.Unit or Vector3.new(0, 0, -1)
					local from = body.Position - flat * 12 + Vector3.new(0, 5, 0)
					cam.CFrame = cam.CFrame:Lerp(CFrame.new(from, body.Position + Vector3.new(0, 1.5, 0)), math.clamp(dt * 8, 0, 1))
				end
			end
			-- interface
			local rel = (playT - T0) / math.max(T1 - T0, 0.01)
			fill.Size = UDim2.fromScale(rel, 1)
			timeL.Text = string.format("%.1f / %.1f s", playT - T0, T1 - T0)
			local lastEv
			for _, e in ipairs(events) do
				if (tonumber(e.t) or 0) <= playT and playT - (tonumber(e.t) or 0) < 4 and e.k ~= "signal" then lastEv = e end
			end
			evText.Text = lastEv and string.format("%s %s", (lastEv.k == "warning" and "⚠️") or (lastEv.k == "ban" and "🔨")
				or (lastEv.k == "admin" and "🛠️") or "🚨", tostring(lastEv.x)) or ""
		end)
		table.insert(conns, gui.AncestryChanged:Connect(function() if not gui.Parent then close() end end))
	end

	------------------------------------------------------------------ 🖥️ ÉCRAN
	screen = function(reset)
		currentScreen = "replays"
		if reset then S.tab = "saved" ; S.shown = 25 ; S.data = nil end
		local body = buildScreen("🎬 REPLAYS ANTI-TRICHE", true, RED, nil, function()
			S.data = nil ; load() ; screen(false)
		end)
		acTabBar(body, 0, {
			{ id = "saved", label = "📼 Sauvegardés" },
			{ id = "live",  label = "🔴 En cours" },
			{ id = "start", label = "➕ Enregistrer" },
		}, S.tab, RED, function(id) S.tab = id ; screen(false) end)
		if not S.data then
			if S.err then note(body, 1, "⚠️ " .. tostring(S.err), C.ORANGE) ; S.err = nil return end
			load()
			note(body, 1, "Chargement…")
			return
		end
		if S.tab == "saved" then
			local list = S.data.list or {}
			if #list == 0 then
				note(body, 1, "Aucun replay. Un replay est sauvegardé automatiquement quand l'anti-cheat bannit "
					.. "(ou prive d'UGC) un joueur qu'il enregistrait, ou avec 💾 dans « En cours ».")
			end
			for i = 1, math.min(#list, S.shown) do
				local e = list[i]
				row(body, i, e.u, string.format("%s  ·  il y a %s", tostring(e.d or e.n or e.u), ago(e.at)),
					string.format("%s · %s images", tostring(e.reason), tostring(e.frames)), "▶ Voir", RED,
					function() task.spawn(watch, e.k) end)
			end
			if #list > S.shown then
				row(body, 9999, 1, "…", (#list - S.shown) .. " de plus", "Voir plus", C.BG_LIGHT,
					function() S.shown += 25 ; screen(false) end)
			end
		elseif S.tab == "live" then
			local live = S.data.live or {}
			if #live == 0 then note(body, 1, "Personne n'est enregistré sur ce serveur en ce moment.") end
			for i, r in ipairs(live) do
				row(body, i * 2, r.u, tostring(r.n), string.format("%s · depuis %d s · caméra %s", r.manual and "manuel" or "anti-cheat",
					r.secs or 0, r.cam and "✅" or "❌"), "💾 Sauver", C.GREEN_DARK, function()
					local res, err = call("save", r.u)
					toast(res and "💾 Replay sauvegardé" or ("⚠️ " .. tostring(err)), res ~= nil)
				end)
				row(body, i * 2 + 1, r.u, "⏹ Arrêter l'enregistrement de " .. tostring(r.n), "", "⏹ Stop", C.RED_DARK, function()
					call("stop", r.u) ; S.data = nil ; screen(false)
				end)
			end
		else
			note(body, 1, "Lance l'enregistrement d'un suspect (2 min glissantes, s'arrête seul après 10 min). "
				.. "Puis 💾 Sauver dans « En cours » quand tu as ta preuve.", C.TEXT_GREY)
			for i, p in ipairs(S.data.online or {}) do
				if p.u ~= player.UserId then
					row(body, 1 + i, p.u, tostring(p.d or p.n), "@" .. tostring(p.n), "🔴 Enregistrer", RED, function()
						local res, err = call("start", p.u)
						toast(res and ("🔴 Enregistrement de " .. tostring(p.n)) or ("⚠️ " .. tostring(err)), res ~= nil)
						S.data = nil ; S.tab = "live" ; screen(false)
					end)
				end
			end
		end
	end

	table.insert(ACTIONS, { id = "banreplays", name = "🎬 REPLAYS", color = RED })
	if economy.HOME_TABS and economy.HOME_TABS[3] and type(economy.HOME_TABS[3].ids) == "table" then
		table.insert(economy.HOME_TABS[3].ids, "banreplays")   -- onglet 🛡️ Sécurité
	end
	local previousOpenAction = openAction
	openAction = function(a)
		if a and a.id == "banreplays" then screen(true) return end
		return previousOpenAction(a)
	end
	print("✅ Bloc 19 chargé — 🎬 Replays anti-triche")
end)()

print("✅ ADMIN PANEL CLIENT chargé (Mobile: " .. tostring(IS_MOBILE) .. ")")
