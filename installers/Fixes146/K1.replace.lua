	-- [Fixes146] 🔭 LUNETTE (Sniper, Barrett, armes à lunette) — version FIABLE
	--   • CENTRE = là où la balle part : calculé dans le MÊME repère que le curseur normal (zone « sûre »
	--     de l'appareil), puis reporté dans l'écran entier. Avant (v143-v145) il était décalé de la marge
	--     de l'encoche : la croix n'était pas là où ça tire ;
	--   • le noir couvre tout l'écran (encoches comprises) ;
	--   • TOUT EST FIXE : plus d'ombres simulées ni d'anneaux, un bord net. Rien n'est réécrit tant que
	--     l'écran ne change pas de taille ; seule la transparence change pendant l'entrée / la sortie ;
	--   • pendant la lunette, les autres interfaces sont éteintes UNE seule fois, jamais « forcées »
	--     (aucune bataille avec les scripts qui rallument leurs interfaces → plus d'alerte, zéro lag),
	--     puis remises comme avant.
	local SCOPE = {
		Size  = 0.94,                      -- diamètre du cercle (part du petit côté de l'écran)
		Lines = Color3.fromRGB(4, 4, 4),   -- couleur du réticule
		Rim   = 0.45,                      -- fin liseré sombre au bord du verre (1 = aucun)
		-- interfaces GARDÉES pendant la lunette (boutons de contrôle + retours de tir)
		Keep = {
			ScopeGui = true, ScopeRef = true, TouchGui = true,
			MobileFireGui = true, MobileAimGui = true, MobileReloadGui = true,
			MobileViewGui = true, MobileInspectGui = true, MechanicsGui = true,
			PvPJumpGui = true, PvPViewGui = true, ShiftLockButton = true,
			DamagePopupContainer = true, HitDirectionGui = true, HeadshotFXGui = true,
			KillFXGui = true, ShieldHitIconGui = true, ChargeBarGui = true, SnapRadiusGui = true,
			CustomBackpack = true,   -- cachée par son propre script (attribut ScopeHideBackpack)
		},
		HideCore = { "Backpack", "PlayerList", "EmotesMenu" },
	}
	local scopeEls, scopeKey, scopeMaskKey = nil, nil, nil
	SCOPE.hideUI = function(on)
		local H = SCOPE.hidden
		local SG = game:GetService("StarterGui")
		local pg = MyPlayer and MyPlayer:FindFirstChild("PlayerGui")
		if not on then
			if not H then return end
			SCOPE.hidden = nil
			for _, c in ipairs(H.conns) do c:Disconnect() end
			for g, want in pairs(H.want) do
				if want and g.Parent and not g.Enabled then g.Enabled = true end
			end
			for _, t in ipairs(H.core) do
				pcall(function() if not SG:GetCoreGuiEnabled(t) then SG:SetCoreGuiEnabled(t, true) end end)
			end
			if H.bp and H.bp.Parent and H.bp:GetAttribute("ScopeHideBackpack") == true then
				H.bp:SetAttribute("ScopeHideBackpack", nil)
			end
			return
		end
		if H or not pg then return end
		H = { want = setmetatable({}, { __mode = "k" }), mine = setmetatable({}, { __mode = "k" }), conns = {}, core = {} }
		SCOPE.hidden = H
		local function take(g)
			if not g:IsA("ScreenGui") or SCOPE.Keep[g.Name] or H.want[g] ~= nil or not g.Enabled then return end
			H.want[g] = true; H.mine[g] = true
			g.Enabled = false   -- UNE fois. Si un script le rallume, on le laisse faire (jamais de bataille).
			table.insert(H.conns, g:GetPropertyChangedSignal("Enabled"):Connect(function()
				-- on n'écrit JAMAIS ici : on retient seulement ce que le jeu veut pour la sortie
				if g.Enabled then H.want[g] = true
				elseif H.mine[g] then H.mine[g] = nil
				else H.want[g] = false end
			end))
		end
		for _, g in ipairs(pg:GetChildren()) do take(g) end
		table.insert(H.conns, pg.ChildAdded:Connect(function(g) if SCOPE.hidden == H then take(g) end end))
		for _, n in ipairs(SCOPE.HideCore) do
			local t = Enum.CoreGuiType[n]
			pcall(function() if SG:GetCoreGuiEnabled(t) then SG:SetCoreGuiEnabled(t, false); table.insert(H.core, t) end end)
		end
		pg:SetAttribute("ScopeHideBackpack", true); H.bp = pg   -- barre d'inventaire (CustomBackpack)
	end
	local function CreateScope()
		if not cfg.ADS.Scope or not MyPlayer then return end
		local pg = MyPlayer:FindFirstChild("PlayerGui"); if not pg then return end
		if ScopeGui then ScopeGui:Destroy() end
		local oldRef = pg:FindFirstChild("ScopeRef"); if oldRef then oldRef:Destroy() end
		local sg = Instance.new("ScreenGui"); sg.Name = "ScopeGui"; sg.ResetOnSpawn = false
		sg.IgnoreGuiInset = true; sg.DisplayOrder = 9; sg.Enabled = false   -- sous les boutons (10)
		sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		pcall(function() sg.ScreenInsets = Enum.ScreenInsets.None end)   -- le noir couvre TOUT l'écran
		pcall(function() sg.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None end)
		local root = Instance.new("Frame"); root.Name = "Canvas"; root.BackgroundTransparency = 1
		root.Size = UDim2.fromScale(1, 1); root.Parent = sg
		-- repère du TIR : exactement le réglage du curseur normal (MobileCursorGui) / WorldToViewportPoint
		local ref = Instance.new("ScreenGui"); ref.Name = "ScopeRef"; ref.ResetOnSpawn = false
		ref.IgnoreGuiInset = true; ref.DisplayOrder = -100
		pcall(function() ref.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets end)
		pcall(function() ref.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None end)
		local refF = Instance.new("Frame"); refF.Name = "Origin"; refF.BackgroundTransparency = 1
		refF.Size = UDim2.fromScale(1, 1); refF.Parent = ref
		ref.Parent = pg
		sg.Destroying:Connect(function() ref:Destroy() end)
		local black = cfg.ADS.ScopeTint or Color3.new(0, 0, 0)
		local function frame(name, color, z)
			local f = Instance.new("Frame"); f.Name = name; f.BorderSizePixel = 0
			f.BackgroundColor3 = color; f.BackgroundTransparency = 1; f.ZIndex = z
			f.AnchorPoint = Vector2.new(0.5, 0.5); f.Parent = root
			return f
		end
		local function ring(name, z)
			local f = frame(name, black, z)
			local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = f
			local s = Instance.new("UIStroke"); s.Color = black; s.Transparency = 1
			s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = f
			return f, s
		end
		local e = { refF = refF, a = -1, bars = {}, ticks = {}, post = {} }
		for _, n in ipairs({ "Top", "Bottom", "Left", "Right" }) do
			local b = frame(n, black, 1); b.AnchorPoint = Vector2.zero; e.bars[n] = b
		end
		e.lens, e.lensS = ring("Lens", 2)   -- noir autour du cercle (couvre les coins)
		e.rim, e.rimS = ring("Rim", 3)      -- fin liseré du bord
		e.thinH, e.thinV = frame("ThinH", SCOPE.Lines, 5), frame("ThinV", SCOPE.Lines, 5)
		for _, n in ipairs({ "L", "R", "U", "D" }) do e.post[n] = frame("Post" .. n, SCOPE.Lines, 5) end
		for i = 1, 4 do table.insert(e.ticks, { frame("Drop" .. i, SCOPE.Lines, 5), "drop", i }) end
		for i = 1, 3 do
			table.insert(e.ticks, { frame("WindL" .. i, SCOPE.Lines, 5), "wind", -i })
			table.insert(e.ticks, { frame("WindR" .. i, SCOPE.Lines, 5), "wind", i })
		end
		e.lines = { e.thinH, e.thinV, e.post.L, e.post.R, e.post.U, e.post.D }
		for _, t in ipairs(e.ticks) do table.insert(e.lines, t[1]) end
		scopeEls, scopeKey, scopeMaskKey = e, nil, nil
		ScopeGui, ScopeCanvas, ScopeScale = sg, root, nil
		sg.Parent = pg
	end
	local function LayoutScope()
		local e = scopeEls
		if not ScopeGui or not e or not ScopeCanvas then return end
		local root = ScopeCanvas
		local vp = root.AbsoluteSize
		if vp.X < 2 or vp.Y < 2 then return end
		local vx, vy = math.floor(vp.X + 0.5), math.floor(vp.Y + 0.5)
		-- centre du tir = milieu de la vue 3D (repère « zone sûre », comme le curseur), reporté dans l'écran entier
		local vs = camera.ViewportSize
		local o = e.refF.AbsolutePosition - root.AbsolutePosition
		local cx = math.floor(vs.X / 2 + o.X + 0.5)
		local cy = math.floor(vs.Y / 2 + o.Y + 0.5)
		if e.vx ~= vx or e.vy ~= vy or e.cx ~= cx or e.cy ~= cy then
			e.vx, e.vy, e.cx, e.cy = vx, vy, cx, cy
			local D = math.floor(math.min(vx, vy) * SCOPE.Size / 2) * 2
			local R = D / 2
			local P = 4   -- les bandes débordent de 4 px : jamais de fente sur les bords
			local function put(f, w, h, x, y) f.Size = UDim2.fromOffset(w, h); f.Position = UDim2.fromOffset(x, y) end
			local top, left = cy - R, cx - R
			put(e.bars.Top, vx + 2 * P, math.max(0, top) + P, -P, -P)
			put(e.bars.Bottom, vx + 2 * P, math.max(0, vy - (top + D)) + P, -P, top + D)
			put(e.bars.Left, math.max(0, left) + P, D, -P, top)
			put(e.bars.Right, math.max(0, vx - (left + D)) + P, D, left + D, top)
			e.lens.Size = UDim2.fromOffset(D, D); e.lens.Position = UDim2.fromOffset(cx, cy)
			e.lensS.Thickness = math.ceil(R * 0.4143) + 6   -- couvre les coins du carré (rayon × (√2 − 1))
			local rw = math.max(2, math.floor(D * 0.006))
			e.rim.Size = UDim2.fromOffset(D - 2 * rw, D - 2 * rw); e.rim.Position = UDim2.fromOffset(cx, cy)
			e.rimS.Thickness = rw
			-- réticule duplex : fils fins au centre, poteaux épais vers le bord
			local tw = math.max(1, math.floor(D * 0.0016 + 0.5))
			local pw = math.max(3, math.floor(D * 0.010 + 0.5))
			local inner = math.floor(R * 0.40)
			put(e.thinH, inner * 2, tw, cx, cy)
			put(e.thinV, tw, inner * 2, cx, cy)
			local pl = math.ceil(R - inner) + 8
			put(e.post.L, pl, pw, cx - (inner + pl / 2), cy)
			put(e.post.R, pl, pw, cx + (inner + pl / 2), cy)
			put(e.post.U, pw, pl, cx, cy - (inner + pl / 2))
			put(e.post.D, pw, pl, cx, cy + (inner + pl / 2))
			for _, t in ipairs(e.ticks) do
				local f, kind, i = t[1], t[2], t[3]
				if kind == "drop" then   -- repères de chute : traits sous le centre, de plus en plus courts
					put(f, math.max(4, math.floor(R * (0.075 - i * 0.008))), tw, cx, cy + math.floor(R * 0.085 * i))
				else                     -- repères de vent : petits traits sur l'horizontale
					put(f, tw, math.max(4, math.floor(R * 0.035)), cx + math.floor(R * 0.10 * i), cy)
				end
			end
		end
		-- transparence : écrite seulement pendant l'entrée / la sortie
		local a = math.clamp(ScopeAlpha, 0, 1)
		if math.abs(a - e.a) > 0.001 then
			e.a = a
			local blackT = 1 - math.clamp(a * 2.5, 0, 1)   -- le noir arrive vite
			for _, b in pairs(e.bars) do b.BackgroundTransparency = blackT end
			e.lensS.Transparency = blackT
			e.rimS.Transparency = 1 - (1 - SCOPE.Rim) * a
			local rt = 1 - a
			for _, f in ipairs(e.lines) do f.BackgroundTransparency = rt end
		end
	end
