	-- [Fixes143] 🔭 LUNETTE REFAITE, look de VRAIE lunette de sniper (toutes les armes à lunette) :
	--   • le NOIR couvre TOUT l'écran, encoches et bords compris (avant : seulement la zone « sûre » de
	--     l'appareil → bords de jeu visibles, et la lentille un peu décalée) ;
	--   • plus de CanvasGroup (dessiné dans une texture : flou ou raté sur beaucoup de téléphones) ;
	--   • réticule DUPLEX comme une vraie lunette de chasse / tactique : poteaux épais aux bords, fils très
	--     fins au centre, petits repères de chute sous le centre et sur l'horizontale. Pas de point lumineux ;
	--   • bord du tube : vignettage doux et progressif (pas de cercle « dessiné ») ;
	--   • OMBRE DU TUBE : quand tu tournes vite, le cercle traîne un tout petit peu puis se recentre (comme
	--     l'œil derrière une vraie lunette). Le réticule, lui, reste TOUJOURS sur l'axe du tir ;
	--   • entrée : le noir arrive tout de suite et le cercle s'ouvre (l'œil arrive sur la lunette).
	--   Perf : de simples cadres, réécrits seulement quand quelque chose change (rien à l'arrêt).
	local SCOPE = {
		Size   = 0.94,                       -- diamètre du cercle (part du petit côté de l'écran)
		Lines  = Color3.fromRGB(4, 4, 4),    -- réticule
		Glass  = Color3.fromRGB(150, 175, 190),
		GlassT = 0.965,                      -- teinte du verre presque invisible (1 = aucune)
		Shadow = 0,                          -- [Fixes145] cercle FIXE, toujours centré sur la croix (avant : 4.0)
		ShadowMax = 0.05,                    -- décalage max (part du diamètre)
	}
	local scopeEls, scopeKey, scopeMaskKey = nil, nil, nil
	-- [Fixes145] 🧹 PENDANT LA LUNETTE : on ne garde que les BOUTONS de contrôle (+ les retours de tir).
	--   Tout le reste (shop, quêtes, compteurs, notifs, barre d'inventaire, liste des joueurs…) est caché
	--   le temps de viser, puis remis EXACTEMENT comme avant. Un menu que le jeu ferme / ouvre pendant
	--   la visée est respecté au retour. Rien n'est détruit.
	SCOPE.Keep = {
		ScopeGui = true, TouchGui = true,                                     -- lunette, joystick / saut Roblox
		MobileFireGui = true, MobileAimGui = true, MobileReloadGui = true,    -- tir, visée, recharge
		MobileViewGui = true, MobileInspectGui = true, MechanicsGui = true,   -- vue, inspection, sprint / glissade
		PvPJumpGui = true, PvPViewGui = true, ShiftLockButton = true,         -- saut PvP, vue PvP, shift-lock
		DamagePopupContainer = true, HitDirectionGui = true, HeadshotFXGui = true,   -- retours de tir
		KillFXGui = true, ShieldHitIconGui = true,
		ChargeBarGui = true, SnapRadiusGui = true,   -- gérés à chaque image par l'arme (sous la lunette)
	}
	SCOPE.HideCore = { "Backpack", "PlayerList", "EmotesMenu" }   -- barre d'inventaire, liste des joueurs, emotes
	SCOPE.hideUI = function(on)
		local H = SCOPE.hidden
		local SG = game:GetService("StarterGui")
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
			return
		end
		if H or not MyPlayer then return end
		local pg = MyPlayer:FindFirstChild("PlayerGui"); if not pg then return end
		H = { want = setmetatable({}, { __mode = "k" }), mine = setmetatable({}, { __mode = "k" }), conns = {}, core = {} }
		SCOPE.hidden = H
		local function take(g)
			if not g:IsA("ScreenGui") or SCOPE.Keep[g.Name] or H.want[g] ~= nil then return end
			H.want[g] = g.Enabled
			if g.Enabled then H.mine[g] = true; g.Enabled = false end
			table.insert(H.conns, g:GetPropertyChangedSignal("Enabled"):Connect(function()
				if SCOPE.hidden ~= H then return end
				if g.Enabled then                       -- le jeu le rallume : on s'en souvient, il reste caché
					H.want[g] = true; H.mine[g] = true; g.Enabled = false
				elseif H.mine[g] then H.mine[g] = nil   -- c'est notre propre écriture
				else H.want[g] = false end              -- le jeu l'a fermé lui-même : il restera fermé
			end))
		end
		for _, g in ipairs(pg:GetChildren()) do take(g) end
		table.insert(H.conns, pg.ChildAdded:Connect(function(g) if SCOPE.hidden == H then take(g) end end))
		for _, n in ipairs(SCOPE.HideCore) do
			local t = Enum.CoreGuiType[n]
			pcall(function() if SG:GetCoreGuiEnabled(t) then SG:SetCoreGuiEnabled(t, false); table.insert(H.core, t) end end)
		end
	end
	local function CreateScope()
		if not cfg.ADS.Scope or not MyPlayer then return end
		local pg = MyPlayer:FindFirstChild("PlayerGui"); if not pg then return end
		if ScopeGui then ScopeGui:Destroy() end
		local sg = Instance.new("ScreenGui"); sg.Name = "ScopeGui"; sg.ResetOnSpawn = false
		sg.IgnoreGuiInset = true; sg.DisplayOrder = 8; sg.Enabled = false   -- [Fixes145] 8 : sous les boutons (10)
		sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		pcall(function() sg.ScreenInsets = Enum.ScreenInsets.None end)   -- TOUT l'écran (encoches comprises)
		local root = Instance.new("Frame"); root.Name = "Canvas"; root.BackgroundTransparency = 1
		root.Size = UDim2.fromScale(1, 1); root.Parent = sg
		local black = cfg.ADS.ScopeTint or Color3.new(0, 0, 0)
		local e = { mask = {}, ret = {}, off = Vector2.zero }
		local function frame(name, color, z)
			local f = Instance.new("Frame"); f.Name = name; f.BorderSizePixel = 0
			f.BackgroundColor3 = color; f.BackgroundTransparency = 1; f.ZIndex = z
			f.AnchorPoint = Vector2.new(0.5, 0.5); f.Parent = root
			return f
		end
		local function round(f) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = f; return f end
		local function stroke(f, base)
			local s = Instance.new("UIStroke"); s.Color = black; s.Transparency = 1
			s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = f
			return s
		end
		-- masque (suit l'ombre du tube)
		e.bars = {}
		for _, n in ipairs({ "Top", "Bottom", "Left", "Right" }) do
			local b = frame(n, black, 1); b.AnchorPoint = Vector2.zero; e.bars[n] = b
		end
		e.glass = round(frame("Glass", SCOPE.Glass, 1))
		e.lens = round(frame("Lens", black, 2)); e.lensS = stroke(e.lens)
		-- vignettage : 9 anneaux, du plus sombre (bord) au plus léger (vers le centre)
		e.vig = {}
		for i = 1, 9 do
			local r = round(frame("Vignette" .. i, black, 3))
			e.vig[i] = { r, stroke(r), 0.18 + (i - 1) / 8 * 0.80 }   -- opacité : 0.82 au bord → 0.02
		end
		-- réticule (fixe, sur l'axe du tir)
		e.thin = { H = frame("ThinH", SCOPE.Lines, 5), V = frame("ThinV", SCOPE.Lines, 5) }
		e.post = {}
		for _, n in ipairs({ "L", "R", "U", "D" }) do e.post[n] = frame("Post" .. n, SCOPE.Lines, 5) end
		e.ticks = {}
		for i = 1, 4 do e.ticks[#e.ticks + 1] = { frame("Drop" .. i, SCOPE.Lines, 5), "drop", i } end
		for i = 1, 3 do
			e.ticks[#e.ticks + 1] = { frame("WindL" .. i, SCOPE.Lines, 5), "wind", -i }
			e.ticks[#e.ticks + 1] = { frame("WindR" .. i, SCOPE.Lines, 5), "wind", i }
		end
		scopeEls, scopeKey, scopeMaskKey = e, nil, nil
		sg.Parent = pg   -- [Fixes144] la lunette est AFFICHÉE (v143 : créée mais jamais posée à l'écran)
		ScopeGui, ScopeCanvas, ScopeScale = sg, root, nil
	end
	local function LayoutScope(dt)
		local e = scopeEls
		if not ScopeGui or not e then return end
		local vp = ScopeGui.AbsoluteSize
		if vp.X < 2 or vp.Y < 2 then vp = camera.ViewportSize end
		vp = Vector2.new(math.floor(vp.X + 0.5), math.floor(vp.Y + 0.5))   -- [Fixes144] tailles entières (écrans à échelle non entière)
		local c = CursorPosLocal()          -- en visée : le vrai axe du tir
		local a = math.clamp(ScopeAlpha, 0, 1)
		local cx, cy = math.floor(c.X + 0.5), math.floor(c.Y + 0.5)
		local Dfull = math.floor(math.min(vp.X, vp.Y) * SCOPE.Size / 2) * 2
		-- ombre du tube : le cercle traîne derrière la rotation de la caméra, puis se recentre
		local cf = camera.CFrame
		if SCOPE.Shadow > 0 and e.prevLook and a > 0.5 then
			local d = cf:VectorToObjectSpace(e.prevLook)          -- où regardait la caméra à l'image d'avant
			local lim = Dfull * SCOPE.ShadowMax
			local want = Vector2.new(math.clamp(d.X * Dfull * SCOPE.Shadow, -lim, lim),
				math.clamp(-d.Y * Dfull * SCOPE.Shadow, -lim, lim))
			e.off = e.off:Lerp(want, math.clamp((dt or 1 / 60) * 10, 0, 1))
			if e.off.Magnitude < 0.5 then e.off = Vector2.zero end
		else
			e.off = Vector2.zero
		end
		e.prevLook = cf.LookVector
		-- entrée : le noir arrive vite, le cercle s'ouvre
		local open = 1   -- [Fixes145] le cercle a sa taille finale tout de suite (il ne « bouge » plus)
		local D = math.floor(Dfull * (0.45 + 0.55 * open) / 2) * 2
		local R = D / 2
		local blackT = 1 - math.clamp(a * 2.5, 0, 1)
		local mx, my = cx + math.floor(e.off.X + 0.5), cy + math.floor(e.off.Y + 0.5)
		local mk = string.format("%d|%d|%d|%d|%d|%.3f", vp.X, vp.Y, mx, my, D, blackT)
		if mk ~= scopeMaskKey then
			scopeMaskKey = mk
			local left, top = mx - R, my - R
			local P = 4   -- les bandes débordent de 4 px : jamais de fente sur les bords
			local function put(f, w, h, x, y) f.Size = UDim2.fromOffset(w, h); f.Position = UDim2.fromOffset(x, y) end
			local function sq(f, s) f.Size = UDim2.fromOffset(s, s); f.Position = UDim2.fromOffset(mx, my) end
			put(e.bars.Top, vp.X + 2 * P, math.max(0, top) + P, -P, -P)
			put(e.bars.Bottom, vp.X + 2 * P, math.max(0, vp.Y - (top + D)) + P, -P, top + D)
			put(e.bars.Left, math.max(0, left) + P, D, -P, top)
			put(e.bars.Right, math.max(0, vp.X - (left + D)) + P, D, left + D, top)
			for _, b in pairs(e.bars) do b.BackgroundTransparency = blackT end
			sq(e.glass, D); e.glass.BackgroundTransparency = 1 - (1 - SCOPE.GlassT) * a
			sq(e.lens, D)
			e.lensS.Thickness = math.ceil(R * 0.4143) + 6   -- couvre les coins du carré (rayon × (√2 − 1))
			e.lensS.Transparency = blackT
			local w = math.max(1, math.floor(D * 0.007))
			for i, v in ipairs(e.vig) do
				sq(v[1], D - 2 * (i - 1) * w - 2 * w)
				v[2].Thickness = w
				v[2].Transparency = 1 - (1 - v[3]) * a
			end
		end
		-- réticule duplex (toujours sur l'axe du tir)
		local rk = string.format("%d|%d|%d|%.3f", cx, cy, Dfull, a)
		if rk ~= scopeKey then
			scopeKey = rk
			local RR = Dfull / 2
			local tw = math.max(1, math.floor(Dfull * 0.0016 + 0.5))   -- fils fins
			local pw = math.max(3, math.floor(Dfull * 0.010 + 0.5))    -- poteaux
			local inner = math.floor(RR * 0.40)
			local rt = 1 - a
			e.thin.H.Size = UDim2.fromOffset(inner * 2, tw); e.thin.H.Position = UDim2.fromOffset(cx, cy)
			e.thin.V.Size = UDim2.fromOffset(tw, inner * 2); e.thin.V.Position = UDim2.fromOffset(cx, cy)
			e.thin.H.BackgroundTransparency = rt; e.thin.V.BackgroundTransparency = rt
			local pl = math.ceil(RR - inner) + 8
			for n, f in pairs(e.post) do
				local dx = (n == "L" and -1) or (n == "R" and 1) or 0
				local dy = (n == "U" and -1) or (n == "D" and 1) or 0
				f.Size = dx ~= 0 and UDim2.fromOffset(pl, pw) or UDim2.fromOffset(pw, pl)
				f.Position = UDim2.fromOffset(cx + dx * (inner + pl / 2), cy + dy * (inner + pl / 2))
				f.BackgroundTransparency = rt
			end
			for _, t in ipairs(e.ticks) do
				local f, kind, i = t[1], t[2], t[3]
				if kind == "drop" then   -- repères de chute : traits horizontaux sous le centre, de plus en plus courts
					local len = math.max(4, math.floor(RR * (0.075 - i * 0.008)))
					f.Size = UDim2.fromOffset(len, tw)
					f.Position = UDim2.fromOffset(cx, cy + math.floor(RR * 0.085 * i))
				else                     -- repères de vent : petits traits verticaux sur l'horizontale
					local len = math.max(4, math.floor(RR * 0.035))
					f.Size = UDim2.fromOffset(tw, len)
					f.Position = UDim2.fromOffset(cx + math.floor(RR * 0.10 * i), cy)
				end
				f.BackgroundTransparency = rt
			end
		end
	end
