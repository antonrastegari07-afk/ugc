-- 📱 MobilePvPButtons — boutons PvP mobile (style « trou ») + saut PvP + munitions + éditeur   [Fixes127]
-- LocalScript (StarterPlayer ▸ StarterPlayerScripts). 100 % LOCAL, MOBILE SEULEMENT (rien sur PC / console).
--
--  • Les boutons des armes (tirer, recharger, ADS, VIEW) et du mouvement (sprint, glissade) gardent LEUR code :
--    ce script change seulement leur LOOK (disque gris, l'icône est un TROU) et leur PLACE / TAILLE.
--  • En PvP (attribut InArena) : un gros bouton SAUT remplace celui de Roblox (maintenir = saute en continu,
--    le double saut marche comme avant) ; la popup d'offres est cachée. Hors PvP : tout redevient comme avant.
--  • Munitions : petite pilule « 30 / 30 » au-dessus de l'inventaire.
--  • En PvP : le bouton lock blanc (ShiftLockButton) est caché, et un bouton VIEW apparaît aussi SANS arme.
--  • Éditeur plein écran (Settings ▸ PVP BUTTONS ▸ EDIT) : touche un bouton, glisse-le, règle sa taille.
--    Sauvegardé avec tes réglages (SettingPvPButtons). Reset = disposition par défaut.
-- ⚡ Optimisé : 0 boucle. Que des événements ; le saut ne tourne (RenderStep) QUE pendant que tu le tiens.

local ENABLED = true
if not ENABLED then return end

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local GuiService        = game:GetService("GuiService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")
local WS = ReplicatedStorage:WaitForChild("WeaponSystem")
local Shared = require(WS:WaitForChild("WeaponSharedState"))
if not Shared.IsMobile() then return end

-- ═══════════════════════════════════════════════════════════════════════════
-- ⚙️ RÉGLAGES
-- ═══════════════════════════════════════════════════════════════════════════
local function asset(id) return (id and id ~= 0) and ("rbxassetid://" .. tostring(id)) or "" end
local ICONS = {   -- PNG « disque blanc + icône transparente » (0 = garde l'ancien look pour ce bouton)
	jump   = asset(138586114678364),
	fire   = asset(95066935785737),
	ads    = asset(100884207211651),
	reload = asset(112404916017745),
	slide  = asset(83273718836942),
	sprint = asset(74387863487405),
	view   = asset(71254662827228),
}
local DISC = {
	Color        = Color3.fromRGB(44, 46, 54),    -- couleur du disque
	Transparency = 0.30,                          -- transparence normale
	Pressed      = 0.08,                          -- quand on appuie
	OnStroke     = Color3.fromRGB(70, 150, 245),  -- anneau BLEU quand c'est ACTIVÉ (sprint, ADS)
}
-- 📐 Disposition par défaut, en pixels d'un écran de 584 px de haut (tout suit la hauteur de l'écran).
--    anchor : br = depuis le coin bas-droit · tr = depuis le coin haut-droit · bc = depuis le bas, au centre
--    a, b = distance du CENTRE du bouton à ce coin · size = diamètre
local REF_H = 584
local DEFAULT = {
	jump   = { anchor = "br", a = 105, b = 114, size = 120 },
	ads    = { anchor = "br", a = 105, b = 262, size = 96 },
	fire   = { anchor = "br", a = 226, b = 196, size = 114 },
	reload = { anchor = "br", a = 332, b = 148, size = 70 },
	slide  = { anchor = "br", a = 250, b = 78,  size = 86 },
	sprint = { anchor = "br", a = 218, b = 326, size = 64 },
	view   = { anchor = "br", a = 290, b = 384, size = 58 },
	exit   = { anchor = "tr", a = 126, b = 150, size = 1.3 },      -- size = échelle du bouton Exit Arena
	ammo   = { anchor = "bc", a = 0,   b = 0,   size = 1, auto = true },   -- auto = au-dessus de l'inventaire
}
local ORDER = { "jump", "fire", "ads", "reload", "slide", "sprint", "view", "exit", "ammo" }
local NAMES = { jump = "Jump", fire = "Fire", ads = "Aim (ADS)", reload = "Reload", slide = "Slide",
	sprint = "Sprint", view = "View", exit = "Exit Arena", ammo = "Ammo" }
local AMMO_W, AMMO_H = 116, 32           -- taille de la pilule de munitions (pixels de référence)
local SIZE_MIN, SIZE_MAX = 0.6, 1.6      -- taille réglable dans l'éditeur (× la taille par défaut)
local SETTING = "SettingPvPButtons"

-- boutons des autres scripts : [ScreenGui] = { [nom du bouton] = id }
local FOREIGN = {
	MobileFireGui   = { FireButton = "fire" },
	MobileReloadGui = { ReloadButton = "reload" },
	MobileAimGui    = { AimButton = "ads" },
	MobileViewGui   = { ViewButton = "view" },
	MechanicsGui    = { SprintButton = "sprint", SlideButton = "slide" },
}

-- ═══════════════════════════════════════════════════════════════════════════
-- 📏 OUTILS ÉCRAN
-- ═══════════════════════════════════════════════════════════════════════════
-- 📐 repère « écran entier » : une ScreenGui vide qui couvre TOUT l'écran. Toutes les positions sont
--    mesurées par rapport à elle → juste, quels que soient la barre Roblox, l'encoche et les réglages
--    de chaque ScreenGui (IgnoreGuiInset, ScreenInsets).
local refGui = Instance.new("ScreenGui")
refGui.Name = "PvPScreenRef"; refGui.ResetOnSpawn = false; refGui.IgnoreGuiInset = true
pcall(function() refGui.ScreenInsets = Enum.ScreenInsets.None end)
refGui.DisplayOrder = -100; refGui.Parent = PG
local function viewport()
	local v = refGui.AbsoluteSize
	if v.X < 2 or v.Y < 2 then
		local cam = workspace.CurrentCamera
		v = cam and cam.ViewportSize or Vector2.new(844, 390)
		if v.X < 2 or v.Y < 2 then v = Vector2.new(844, 390) end
	end
	return v.X, v.Y
end
local function K() local _, h = viewport() return h / REF_H end
-- coin haut-gauche (coordonnées ÉCRAN) de l'espace où est placé un objet (+ petite correction mesurée)
local corr = setmetatable({}, { __mode = "k" })
local function originOf(parent)
	local r, p = refGui.AbsolutePosition, parent.AbsolutePosition
	local c = corr[parent]
	return p.X - r.X + (c and c.X or 0), p.Y - r.Y + (c and c.Y or 0)
end
-- ✅ contrôle UNE fois après l'affichage : si l'objet n'est pas pile où on le voulait (ScreenGui avec
--    des marges spéciales), on mémorise l'écart pour son parent et on le replace. Pas de boucle.
local target, checking = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
local tries = setmetatable({}, { __mode = "k" })   -- max 3 corrections par objet (jamais de boucle)
local function verify(obj, x, y, again)
	-- on retient la correction utilisée pour CE placement (plusieurs boutons peuvent partager un parent)
	target[obj] = { Vector2.new(x, y), obj.Parent, corr[obj.Parent] or Vector2.zero }
	if checking[obj] then return end
	checking[obj] = true
	RunService.Heartbeat:Once(function()
		checking[obj] = nil
		local t = target[obj]
		local parent = obj.Parent
		if not (t and parent and parent == t[2] and obj.Visible) then return end
		local sg = obj:FindFirstAncestorWhichIsA("LayerCollector")
		if not (sg and sg.Enabled) then return end
		local at = obj.AbsolutePosition + obj.AbsoluteSize * obj.AnchorPoint - refGui.AbsolutePosition
		local d = t[1] - at
		if d.Magnitude > 1.5 and d.Magnitude < 600 and (tries[obj] or 0) < 3 then
			tries[obj] = (tries[obj] or 0) + 1
			corr[parent] = t[3] + d
			again()
		end
	end)
end
local function toScreen(e)
	local W, H = viewport(); local k = H / REF_H
	if e.anchor == "tr" then return W - e.a * k, e.b * k end
	if e.anchor == "bc" then return W / 2 + e.a * k, H - e.b * k end
	return W - e.a * k, H - e.b * k
end
local function fromScreen(anchor, x, y)
	local W, H = viewport(); local k = H / REF_H
	if anchor == "tr" then return (W - x) / k, y / k end
	if anchor == "bc" then return (x - W / 2) / k, (H - y) / k end
	return (W - x) / k, (H - y) / k
end

-- ═══════════════════════════════════════════════════════════════════════════
-- 💾 DISPOSITION (défaut + tes changements sauvegardés)
-- ═══════════════════════════════════════════════════════════════════════════
local layout = {}
local function copy(t) local c = {} for k, v in pairs(t) do c[k] = v end return c end
local function decode(s)
	local out = {}
	for id, d in pairs(DEFAULT) do out[id] = copy(d) end
	if type(s) ~= "string" or s:sub(1, 3) ~= "v1;" then return out end
	for id, a, b, sz in s:gmatch("(%a+)=(%-?[%d%.]+),(%-?[%d%.]+),([%d%.]+)") do
		local e = out[id]
		a, b, sz = tonumber(a), tonumber(b), tonumber(sz)
		if e and a and b and sz then
			local rel = math.clamp(sz, SIZE_MIN, SIZE_MAX)
			e.a, e.b, e.auto = a, b, nil
			e.size = (id == "exit" or id == "ammo") and rel or rel * DEFAULT[id].size
		end
	end
	return out
end
local function encode(l)
	local parts = { "v1" }
	for _, id in ipairs(ORDER) do
		local e, d = l[id], DEFAULT[id]
		local changed = e.auto ~= d.auto or math.abs(e.a - d.a) > 0.5 or math.abs(e.b - d.b) > 0.5
			or math.abs(e.size - d.size) > 0.001
		if changed and not e.auto then
			local rel = (id == "exit" or id == "ammo") and e.size or e.size / d.size
			table.insert(parts, string.format("%s=%.1f,%.1f,%.2f", id, e.a, e.b, rel))
		end
	end
	if #parts == 1 then return "default" end
	return table.concat(parts, ";")
end
layout = decode(LP:GetAttribute(SETTING))

-- ═══════════════════════════════════════════════════════════════════════════
-- 🎨 STYLE « TROU » + PLACEMENT DES BOUTONS EXISTANTS
-- ═══════════════════════════════════════════════════════════════════════════
local managed = {}                                   -- [bouton] = id
local applying = setmetatable({}, { __mode = "k" })  -- [objet] = true pendant qu'on le modifie
local relayoutAll

local function hole(btn, id)
	local img = btn:FindFirstChild("PvPHole")
	if not img then
		img = Instance.new("ImageLabel")
		img.Name = "PvPHole"; img.BackgroundTransparency = 1; img.Active = false
		img.Size = UDim2.fromScale(1, 1); img.ScaleType = Enum.ScaleType.Fit
		img.ZIndex = btn.ZIndex + 1
		local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = img
		local s = Instance.new("UIStroke"); s.Name = "OnRing"; s.Thickness = 3; s.Color = DISC.OnStroke
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Transparency = 1; s.Parent = img
		img.Parent = btn
	end
	img.Image = ICONS[id]
	img.ImageColor3 = DISC.Color
	img.ImageTransparency = DISC.Transparency
	return img
end
-- état visuel lu sur la transparence que les scripts d'origine donnent au fond du bouton
local function paintState(btn, v)
	local img = btn:FindFirstChild("PvPHole"); if not img then return end
	local ring = img:FindFirstChild("OnRing")
	local id = managed[btn]
	local pressed = v < 0.3
	local toggle = (id == "sprint" or id == "ads")
	if toggle then
		img.ImageTransparency = pressed and DISC.Pressed + 0.08 or DISC.Transparency
		if ring then ring.Transparency = (v < 0.45) and 0.05 or 1 end
	else
		img.ImageTransparency = pressed and DISC.Pressed or DISC.Transparency
	end
end

local placeButton
function placeButton(btn, id)
	local e = layout[id]; if not (e and btn.Parent) then return end
	local k = K()
	local x, y = toScreen(e)
	local ox, oy = originOf(btn.Parent)
	local d = math.floor(e.size * k + 0.5)
	applying[btn] = true
	btn.AnchorPoint = Vector2.new(0.5, 0.5)
	btn.Size = UDim2.fromOffset(d, d)
	btn.Position = UDim2.fromOffset(math.floor(x - ox + 0.5), math.floor(y - oy + 0.5))
	applying[btn] = nil
	verify(btn, x, y, function() placeButton(btn, id) end)
end

local function adopt(btn, id)
	if managed[btn] then placeButton(btn, id) return end
	managed[btn] = id
	if ICONS[id] ~= "" then
		hole(btn, id)
		-- l'ancien look disparaît (le code du bouton, lui, ne change pas). Les scripts d'origine posent
		-- le bouton PUIS lui ajoutent son icône / contour → on regarde aussi ce qui arrive après.
		local function hideOld(ch)
			if ch.Name == "PvPHole" then return end
			if ch:IsA("ImageLabel") then ch.ImageTransparency = 1
			elseif ch:IsA("TextLabel") then ch.TextTransparency = 1; ch.TextStrokeTransparency = 1
			elseif ch:IsA("UIStroke") then ch.Enabled = false end
		end
		for _, ch in ipairs(btn:GetChildren()) do hideOld(ch) end
		btn.ChildAdded:Connect(hideOld)
		if btn:IsA("TextButton") then btn.TextTransparency = 1; btn.TextStrokeTransparency = 1 end
		if btn:IsA("ImageButton") then btn.ImageTransparency = 1 end
		local start = btn.BackgroundTransparency
		applying[btn] = true; btn.BackgroundTransparency = 1; applying[btn] = nil
		paintState(btn, start)
		btn:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
			if applying[btn] then return end
			local v = btn.BackgroundTransparency
			if v >= 0.999 then return end
			paintState(btn, v)
			applying[btn] = true; btn.BackgroundTransparency = 1; applying[btn] = nil
		end)
	end
	-- un autre script le remet à son ancienne place / taille → on le replace (une fois, après lui)
	local queued = false
	local function again()
		if applying[btn] or queued then return end
		queued = true
		task.defer(function() queued = false; if btn.Parent then placeButton(btn, id) end end)
	end
	btn:GetPropertyChangedSignal("Position"):Connect(again)
	btn:GetPropertyChangedSignal("Size"):Connect(again)
	btn:GetPropertyChangedSignal("AnchorPoint"):Connect(again)
	btn.AncestryChanged:Connect(function() if not btn.Parent then managed[btn] = nil end end)
	placeButton(btn, id)
end

local function watchForeignGui(g)
	local map = FOREIGN[g.Name]; if not map then return end
	local function try(ch) local id = map[ch.Name]; if id and ch:IsA("GuiButton") then adopt(ch, id) end end
	for _, ch in ipairs(g:GetChildren()) do try(ch) end
	g.ChildAdded:Connect(try)
end

-- ═══════════════════════════════════════════════════════════════════════════
-- 🚪 EXIT ARENA (déplacé sous la barre du haut ; taille = UIScale, l'animation d'origine reste)
-- ═══════════════════════════════════════════════════════════════════════════
local exitFrame
local EXIT_W, EXIT_H = 70, 40          -- taille du bouton Exit Arena sur mobile (script d'origine)
local function exitScale(e) return math.clamp(e.size, SIZE_MIN, SIZE_MAX) * math.clamp(K() / 0.66, 0.85, 1.6) end
-- centre du bouton Exit : jamais sur la barre du haut (celle de Roblox + tes boutons du haut)
local function exitCenter(e)
	local x, y = toScreen(e)
	local h = EXIT_H * exitScale(e)
	local minY = GuiService:GetGuiInset().Y + 14 + h / 2
	return x, math.max(y, minY)
end
local placeExit
function placeExit()
	if not (exitFrame and exitFrame.Parent) then return end
	local e = layout.exit
	local x, y = exitCenter(e)
	local ox, oy = originOf(exitFrame.Parent)
	applying[exitFrame] = true
	exitFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	exitFrame.Position = UDim2.fromOffset(math.floor(x - ox + 0.5), math.floor(y - oy + 0.5))
	applying[exitFrame] = nil
	local sc = exitFrame:FindFirstChild("PvPScale") or Instance.new("UIScale")
	sc.Name = "PvPScale"; sc.Scale = exitScale(e)
	sc.Parent = exitFrame
	verify(exitFrame, x, y, placeExit)
end
local function adoptExit(f)
	if exitFrame == f then return end
	exitFrame = f
	f:GetPropertyChangedSignal("Position"):Connect(function()
		if not applying[f] then task.defer(placeExit) end
	end)
	f:GetPropertyChangedSignal("AnchorPoint"):Connect(function()
		if not applying[f] then task.defer(placeExit) end
	end)
	-- il apparaît en arrivant dans l'arène → on vérifie sa place à ce moment-là
	f:GetPropertyChangedSignal("Visible"):Connect(function() if f.Visible then task.defer(placeExit) end end)
	placeExit()
end

-- ═══════════════════════════════════════════════════════════════════════════
-- 🔢 MUNITIONS : petite pilule au-dessus de l'inventaire
-- ═══════════════════════════════════════════════════════════════════════════
local ammoHud
local FONT = Font.fromEnum(Enum.Font.FredokaOne)
local function hotbarRect()
	local cb = PG:FindFirstChild("CustomBackpack")
	local hb = cb and cb:FindFirstChild("Hotbar", true)
	if hb and hb.AbsoluteSize.X > 4 then
		local p = hb.AbsolutePosition - refGui.AbsolutePosition
		return p.X, p.Y, hb.AbsoluteSize.X, hb.AbsoluteSize.Y
	end
	return nil
end
local function ammoCenter(e)
	e = e or layout.ammo
	local k = K()
	local w, h = AMMO_W * k * e.size, AMMO_H * k * e.size
	if e.auto then
		local x, y, hw = hotbarRect()
		if x then
			return math.max(x + hw / 2, x + hw - w / 2), y - 6 * k - h / 2, w, h
		end
		local W, H = viewport()
		return W / 2, H - 108 * k, w, h
	end
	local cx, cy = toScreen(e)
	return cx, cy, w, h
end
local placeAmmo
function placeAmmo()
	if not (ammoHud and ammoHud.Parent) then return end
	local cx, cy, w, h = ammoCenter()
	local ox, oy = originOf(ammoHud.Parent)
	applying[ammoHud] = true
	ammoHud.AnchorPoint = Vector2.new(0.5, 0.5)
	ammoHud.Size = UDim2.fromOffset(math.floor(w + 0.5), math.floor(h + 0.5))
	ammoHud.Position = UDim2.fromOffset(math.floor(cx - ox + 0.5), math.floor(cy - oy + 0.5))
	applying[ammoHud] = nil
	verify(ammoHud, cx, cy, placeAmmo)
end
local function styleAmmo(hud)
	ammoHud = hud
	applying[hud] = true
	-- ⚠️ le cadre d'origine a le vieux style Roblox « RobloxRound » qui dessine SA PROPRE image (d'où
	--    les doubles bords et le texte barré) → style normal, on dessine nous-mêmes la pilule
	hud.Style = Enum.FrameStyle.Custom
	hud.BackgroundColor3 = Color3.fromRGB(18, 20, 26); hud.BackgroundTransparency = 0.2; hud.BorderSizePixel = 0
	applying[hud] = nil
	local corner = hud:FindFirstChildWhichIsA("UICorner") or Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0); corner.Parent = hud
	local function tidy(ch)
		if ch.Name == "PvPAmmoText" or ch.Name == "PvPAmmoBar" or ch.Name == "EmptyMagLabel" then return end
		if ch:IsA("UIStroke") then ch.Enabled = false
		elseif ch:IsA("UIPadding") then
			ch.PaddingTop, ch.PaddingBottom, ch.PaddingLeft, ch.PaddingRight = UDim.new(), UDim.new(), UDim.new(), UDim.new()
		elseif ch.Name == "ClipAmmo" and ch:IsA("TextLabel") then
			ch.TextTransparency = 1; ch.TextStrokeTransparency = 1
		elseif ch:IsA("GuiObject") then ch.Visible = false end
	end
	for _, ch in ipairs(hud:GetChildren()) do tidy(ch) end
	hud.ChildAdded:Connect(function(ch)
		tidy(ch)
		if ch.Name == "EmptyMagLabel" and ch:IsA("TextLabel") then
			ch.FontFace = FONT; ch.TextSize = 15
		end
	end)
	local empty = hud:FindFirstChild("EmptyMagLabel")
	if empty and empty:IsA("TextLabel") then empty.FontFace = FONT; empty.TextSize = 15 end

	local txt = hud:FindFirstChild("PvPAmmoText") or Instance.new("TextLabel")
	txt.Name = "PvPAmmoText"; txt.BackgroundTransparency = 1; txt.RichText = true
	txt.Size = UDim2.new(1, -8, 1, -7); txt.Position = UDim2.fromOffset(4, 0); txt.TextYAlignment = Enum.TextYAlignment.Center
	txt.FontFace = FONT; txt.TextScaled = false; txt.TextColor3 = Color3.new(1, 1, 1)
	txt.ZIndex = hud.ZIndex + 2; txt.Parent = hud
	local barBg = hud:FindFirstChild("PvPAmmoBar") or Instance.new("Frame")
	barBg.Name = "PvPAmmoBar"; barBg.BorderSizePixel = 0
	barBg.BackgroundColor3 = Color3.new(1, 1, 1); barBg.BackgroundTransparency = 0.82
	barBg.AnchorPoint = Vector2.new(0.5, 1); barBg.Position = UDim2.new(0.5, 0, 1, -3)
	barBg.Size = UDim2.new(1, -20, 0, 3); barBg.ZIndex = hud.ZIndex + 1; barBg.Parent = hud
	local fill = barBg:FindFirstChild("Fill") or Instance.new("Frame")
	fill.Name = "Fill"; fill.BorderSizePixel = 0; fill.BackgroundColor3 = Color3.fromRGB(255, 205, 70)
	fill.ZIndex = barBg.ZIndex + 1; fill.Parent = barBg
	for _, o in ipairs({ barBg, fill }) do
		local c = o:FindFirstChildWhichIsA("UICorner") or Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0); c.Parent = o
	end
	local clip = hud:FindFirstChild("ClipAmmo")
	local function refresh()
		local s = clip and clip.Text or ""
		local cur, max = s:match("(%d+)%s*/%s*(%d+)")
		cur, max = tonumber(cur), tonumber(max)
		local hh = math.max(10, hud.AbsoluteSize.Y)
		txt.TextSize = math.floor(hh * 0.6)
		if not cur then txt.Text = s return end
		local red = cur == 0
		txt.Text = string.format('<font color="%s">%d</font><font color="#B9BCC8" size="%d"> / %d</font>',
			red and "#FF4B4B" or "#FFFFFF", cur, math.max(8, math.floor(hh * 0.4)), max)
		local f = (max and max > 0) and math.clamp(cur / max, 0, 1) or 0
		fill.Size = UDim2.fromScale(f, 1)
		fill.BackgroundColor3 = red and Color3.fromRGB(255, 75, 75) or Color3.fromRGB(255, 205, 70)
	end
	if clip then clip:GetPropertyChangedSignal("Text"):Connect(refresh) end
	hud:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh)
	local function again() if not applying[hud] then task.defer(placeAmmo) end end
	hud:GetPropertyChangedSignal("Position"):Connect(again)
	hud:GetPropertyChangedSignal("Size"):Connect(again)
	placeAmmo(); refresh()
end
local function watchWeaponHud(g)
	-- le script de l'arme stylise le panneau juste après l'avoir posé → on passe APRÈS lui
	task.defer(function()
		local hud = g.Parent and g:FindFirstChild("AmmoHud")
		if hud then styleAmmo(hud) end
	end)
end
local hotbarHooked
local function hookHotbar()
	if hotbarHooked then return end
	local cb = PG:FindFirstChild("CustomBackpack")
	local hb = cb and cb:FindFirstChild("Hotbar", true)
	if not hb then return end
	hotbarHooked = hb
	hb:GetPropertyChangedSignal("AbsolutePosition"):Connect(placeAmmo)
	hb:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeAmmo)
end

-- ═══════════════════════════════════════════════════════════════════════════
-- ⬆️ SAUT PvP + popup d'offres + saut Roblox (seulement en PvP)
-- ═══════════════════════════════════════════════════════════════════════════
local inPvP = false
local jumpGui = Instance.new("ScreenGui")
jumpGui.Name = "PvPJumpGui"; jumpGui.ResetOnSpawn = false; jumpGui.IgnoreGuiInset = true
jumpGui.DisplayOrder = 20; jumpGui.Enabled = false; jumpGui.Parent = PG
pcall(function() jumpGui.ScreenInsets = Enum.ScreenInsets.None end)
local jumpBtn = Instance.new("ImageButton")
jumpBtn.Name = "JumpButton"; jumpBtn.BackgroundTransparency = 1; jumpBtn.Image = ""
jumpBtn.AutoButtonColor = false; jumpBtn.Active = true; jumpBtn.Parent = jumpGui
managed[jumpBtn] = "jump"
local jumpImg = hole(jumpBtn, "jump")

local JUMP_BIND = "PvPJumpHold"
local jumpInput
local function stopJump()
	if not jumpInput then return end
	Shared.ReleaseTouch(jumpInput)
	jumpInput = nil
	RunService:UnbindFromRenderStep(JUMP_BIND)
	jumpImg.ImageTransparency = DISC.Transparency
end
jumpBtn.InputBegan:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.Touch or jumpInput then return end
	if not Shared.ClaimTouch(input) then return end
	jumpInput = input
	jumpImg.ImageTransparency = DISC.Pressed
	-- comme le bouton de Roblox : « saut demandé » à chaque image tant qu'on tient
	-- (après le module de contrôle de Roblox, qui remet Jump à false à chaque image)
	RunService:BindToRenderStep(JUMP_BIND, Enum.RenderPriority.Input.Value + 1, function()
		local char = LP.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then hum.Jump = true end
	end)
end)
UserInputService.InputEnded:Connect(function(input) if input == jumpInput then stopJump() end end)

-- 🔒 garde une propriété forcée en PvP, et rend EXACTEMENT la valeur voulue par le jeu à la sortie.
--    (on compte NOS changements : avec les événements différés de Roblox, un simple drapeau ne suffit pas)
local function forcer(obj, prop, forcedValue)
	local wanted, on, own = obj[prop], false, 0
	local function write(v)
		if obj[prop] ~= v then own += 1; obj[prop] = v end
	end
	obj:GetPropertyChangedSignal(prop):Connect(function()
		if own > 0 then own -= 1; return end      -- c'était nous
		wanted = obj[prop]                        -- c'est le jeu : on retient ce qu'il veut
		if on and obj[prop] ~= forcedValue then write(forcedValue) end
	end)
	return function(state)
		if state == on then return end
		on = state
		if on then wanted = obj[prop]; write(forcedValue) else write(wanted) end
	end
end
-- 👁️ bouton VIEW SANS arme (avec une arme, c'est celui de l'arme qui est là) : même fonction que la touche B
local viewGui = Instance.new("ScreenGui")
viewGui.Name = "PvPViewGui"; viewGui.ResetOnSpawn = false; viewGui.IgnoreGuiInset = true
viewGui.DisplayOrder = 20; viewGui.Enabled = false; viewGui.Parent = PG
pcall(function() viewGui.ScreenInsets = Enum.ScreenInsets.None end)
local viewBtn = Instance.new("ImageButton")
viewBtn.Name = "ViewButton"; viewBtn.BackgroundTransparency = 1; viewBtn.Image = ""
viewBtn.AutoButtonColor = false; viewBtn.Active = true; viewBtn.Parent = viewGui
managed[viewBtn] = "view"
local viewImg = hole(viewBtn, "view")
local viewInput, viewStart
viewBtn.InputBegan:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.Touch or viewInput then return end
	if not Shared.ClaimTouch(input) then return end
	viewInput, viewStart = input, Vector2.new(input.Position.X, input.Position.Y)
	viewImg.ImageTransparency = DISC.Pressed
end)
UserInputService.InputEnded:Connect(function(input)
	if input ~= viewInput then return end
	viewInput = nil
	Shared.ReleaseTouch(input)
	viewImg.ImageTransparency = DISC.Transparency
	if (Vector2.new(input.Position.X, input.Position.Y) - viewStart).Magnitude <= 20 then Shared.ToggleMode() end
end)
local function refreshView()
	local on = inPvP and PG:FindFirstChild("MobileViewGui") == nil
	viewGui.Enabled = on
	if on then placeButton(viewBtn, "view") end
end

local robloxJump, offers, lockBtns = {}, {}, {}
local function setPvP(state)
	inPvP = state
	jumpGui.Enabled = state
	if not state then stopJump() end
	for _, f in pairs(robloxJump) do f(state) end
	for _, f in pairs(offers) do f(state) end
	for _, f in pairs(lockBtns) do f(state) end
	if state then placeButton(jumpBtn, "jump") end
	refreshView()
end
-- 🔒 le bouton lock blanc (StarterGui ▸ ShiftLockButton) ne sert à rien en PvP → caché, puis rendu tel quel
local function hookLockGui(g)
	local function look(b)
		if lockBtns[b] or not b:IsA("GuiButton") then return end
		lockBtns[b] = forcer(b, "Visible", false)
		if inPvP then lockBtns[b](true) end
		b.AncestryChanged:Connect(function() if not b:IsDescendantOf(PG) then lockBtns[b] = nil end end)
	end
	for _, b in ipairs(g:GetChildren()) do look(b) end
	g.ChildAdded:Connect(look)
end
local function hookRobloxJump(b)
	if robloxJump[b] then return end
	robloxJump[b] = forcer(b, "Visible", false)
	if inPvP then robloxJump[b](true) end
	b.AncestryChanged:Connect(function() if not b.Parent then robloxJump[b] = nil end end)
end
local function hookOffers(g)
	if offers[g] or not g:IsA("ScreenGui") then return end
	offers[g] = forcer(g, "Enabled", false)
	if inPvP then offers[g](true) end
	g.AncestryChanged:Connect(function() if not g.Parent then offers[g] = nil end end)
end
local function hookTouchGui(tg)
	local function look(d) if d.Name == "JumpButton" and d:IsA("GuiButton") then hookRobloxJump(d) end end
	for _, d in ipairs(tg:GetDescendants()) do look(d) end
	tg.DescendantAdded:Connect(look)
end

-- ═══════════════════════════════════════════════════════════════════════════
-- 🔁 BRANCHEMENTS
-- ═══════════════════════════════════════════════════════════════════════════
relayoutAll = function()
	for btn, id in pairs(managed) do if btn.Parent then placeButton(btn, id) end end
	placeExit(); placeAmmo()
end
local function onGui(g)
	if FOREIGN[g.Name] then watchForeignGui(g) end
	if g.Name == "TouchGui" then hookTouchGui(g) end
	if g.Name == "Offers" then hookOffers(g) end
	if g.Name == "ShiftLockButton" then hookLockGui(g) end
	if g.Name == "MobileViewGui" then task.defer(refreshView) end
	if g.Name == "CustomBackpack" then task.defer(function() hookHotbar(); placeAmmo() end) end
	if g.Name == "ExitArenaGui" then
		local f = g:FindFirstChild("ExitFrame")
		if f then adoptExit(f) else
			g.ChildAdded:Connect(function(c) if c.Name == "ExitFrame" then adoptExit(c) end end)
		end
	end
	if g:GetAttribute("WeaponHud") == true then watchWeaponHud(g) end
end
for _, g in ipairs(PG:GetChildren()) do onGui(g) end
PG.ChildAdded:Connect(onGui)
PG.ChildRemoved:Connect(function(g) if g.Name == "MobileViewGui" then task.defer(refreshView) end end)
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	table.clear(tries); table.clear(corr)   -- écran tourné / redimensionné : on remesure
	relayoutAll()
end)
LP:GetAttributeChangedSignal(SETTING):Connect(function()
	layout = decode(LP:GetAttribute(SETTING)); relayoutAll()
end)
LP:GetAttributeChangedSignal("InArena"):Connect(function() setPvP(LP:GetAttribute("InArena") == true) end)
setPvP(LP:GetAttribute("InArena") == true)
LP.CharacterAdded:Connect(stopJump)

-- ═══════════════════════════════════════════════════════════════════════════
-- ✏️ ÉDITEUR PLEIN ÉCRAN (ouvert depuis Settings)
-- ═══════════════════════════════════════════════════════════════════════════
local editing = false
-- 🎨 même style que le panneau Settings (couleurs, polices, boutons 3D)
local COL3D = {   -- dessus, dessous, socle
	green = { Color3.fromRGB(40, 185, 80),  Color3.fromRGB(12, 115, 42), Color3.fromRGB(8, 65, 25) },
	red   = { Color3.fromRGB(245, 70, 65),  Color3.fromRGB(180, 25, 35), Color3.fromRGB(105, 12, 22) },
	grey  = { Color3.fromRGB(88, 94, 112),  Color3.fromRGB(50, 54, 68),  Color3.fromRGB(28, 30, 40) },
}
local function settingsTheme()
	local T = { Dark = Color3.fromRGB(9, 11, 16), White = Color3.fromRGB(240, 242, 247), Sub = Color3.fromRGB(165, 175, 192),
		Accent = DISC.OnStroke, Off = Color3.fromRGB(58, 62, 78), Family = "rbxasset://fonts/families/BuilderSans.json" }
	pcall(function()
		local cs = WS:FindFirstChild("CombatSettings")
		local st = cs and require(cs).Style
		if type(st) == "table" then
			T.Dark = st.Dark or T.Dark; T.White = st.White or T.White; T.Sub = st.Sub or T.Sub
			T.Family = st.FontFamily or T.Family
		end
	end)
	return T
end

local function openEditor()
	if editing then return end
	editing = true
	local T = settingsTheme()
	local F = { Bold = Font.new(T.Family, Enum.FontWeight.Bold), Medium = Font.new(T.Family, Enum.FontWeight.Medium) }
	local work = {}
	for id, e in pairs(layout) do work[id] = copy(e) end
	-- l'auto de la pilule de munitions devient une vraie position (pour pouvoir la déplacer)
	do
		local cx, cy = ammoCenter()
		local a, b = fromScreen("bc", cx, cy)
		work.ammo.a, work.ammo.b = a, b
		work.ammo.autoWas = work.ammo.auto
	end

	-- 🙈 on cache TOUT le reste (et on le remet exactement comme avant à la fin)
	local hidden = {}
	for _, g in ipairs(PG:GetChildren()) do
		if g:IsA("LayerCollector") and g.Enabled and g ~= refGui then g.Enabled = false; table.insert(hidden, g) end
	end

	local function new(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		if parent then o.Parent = parent end
		return o
	end
	local function corner(o, r) return new("UICorner", { CornerRadius = r }, o) end

	local gui = new("ScreenGui", { Name = "PvPButtonEditor", ResetOnSpawn = false, IgnoreGuiInset = true,
		DisplayOrder = 1000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	pcall(function() gui.ScreenInsets = Enum.ScreenInsets.None end)
	local bg = new("TextButton", { Name = "Backdrop", Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45 }, gui)

	-- 👻 les boutons à placer : BLANCS et OPAQUES (l'icône est le trou), avec leur NOM au-dessus
	local ghosts, tags, rings, selected = {}, {}, {}, nil
	local function ghostSize(id)
		local e = work[id]; local k = K()
		if id == "exit" then local s = exitScale(e) return EXIT_W * s, EXIT_H * s end
		if id == "ammo" then return AMMO_W * k * e.size, AMMO_H * k * e.size end
		local d = e.size * k; return d, d
	end
	local function ghostCenter(id)
		if id == "exit" then return exitCenter(work.exit) end
		return toScreen(work[id])
	end
	local function placeGhost(id)
		local g = ghosts[id]
		local w, h = ghostSize(id)
		local x, y = ghostCenter(id)
		g.Size = UDim2.fromOffset(math.floor(w + 0.5), math.floor(h + 0.5))
		g.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
	end
	local tagSize = math.clamp(math.floor(15 * K() / 0.7 + 0.5), 12, 22)

	-- 🧰 panneau (à gauche, là où il n'y a pas de bouton PvP) — style Settings
	local PW, PH = 300, 266
	local panel = new("Frame", { Name = "Panel", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.04, 0, 0.5, 0),
		Size = UDim2.fromOffset(PW, PH), BackgroundColor3 = T.Dark, BackgroundTransparency = 0.04, Active = true, ZIndex = 20 }, bg)
	corner(panel, UDim.new(0, 12))
	local _, VH = viewport()
	new("UIScale", { Scale = math.clamp(VH * 0.66 / PH, 0.6, 1.3) }, panel)
	new("TextLabel", { BackgroundTransparency = 1, Text = "PvP BUTTONS", Font = Enum.Font.FredokaOne, TextSize = 26,
		TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(18, 8), Size = UDim2.new(1, -36, 0, 40), ZIndex = 21 }, panel)
	new("TextLabel", { BackgroundTransparency = 1, Text = "Tap a button, then drag it where you want it.",
		FontFace = F.Medium, TextSize = 15, TextColor3 = T.Sub, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(18, 48), Size = UDim2.new(1, -36, 0, 38), ZIndex = 21 }, panel)
	-- carte : bouton choisi + taille
	local cardF = new("Frame", { Position = UDim2.fromOffset(14, 92), Size = UDim2.new(1, -28, 0, 94),
		BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.94, ZIndex = 21 }, panel)
	corner(cardF, UDim.new(0, 10))
	local selText = new("TextLabel", { BackgroundTransparency = 1, FontFace = F.Bold, TextSize = 18, TextColor3 = T.White,
		TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 0, 24),
		ZIndex = 22 }, cardF)
	local noneText = new("TextLabel", { BackgroundTransparency = 1, FontFace = F.Medium, TextSize = 15, TextColor3 = T.Sub,
		Text = "Then use the slider here to change its size.", TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(12, 40), Size = UDim2.new(1, -24, 0, 44), ZIndex = 22 }, cardF)
	local sizeRow = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 46),
		Size = UDim2.new(1, -24, 0, 34), ZIndex = 22 }, cardF)
	new("TextLabel", { BackgroundTransparency = 1, FontFace = F.Bold, TextSize = 15, TextColor3 = T.Sub, Text = "Size",
		TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(0, 44, 1, 0), ZIndex = 22 }, sizeRow)
	local track = new("TextButton", { Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 48, 0.5, 0), Size = UDim2.new(1, -110, 0, 10), BackgroundColor3 = T.Off, ZIndex = 22 }, sizeRow)
	corner(track, UDim.new(1, 0))
	local sizeFill = new("Frame", { BackgroundColor3 = T.Accent, BorderSizePixel = 0, ZIndex = 23 }, track)
	corner(sizeFill, UDim.new(1, 0))
	local sizeKnob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 24 }, track)
	corner(sizeKnob, UDim.new(1, 0))
	local sizeText = new("TextLabel", { BackgroundTransparency = 1, FontFace = F.Bold, TextSize = 16, TextColor3 = T.White,
		TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 54, 1, 0), ZIndex = 22 }, sizeRow)
	-- boutons 3D (mêmes que dans Settings)
	local row = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 200),
		Size = UDim2.new(1, -28, 0, 52), ZIndex = 21 }, panel)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
		HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, row)
	local function button3D(label, col, order)
		local depth = 4
		local slot = new("Frame", { Size = UDim2.fromOffset(84, 52), BackgroundTransparency = 1, LayoutOrder = order, ZIndex = 21 }, row)
		local edge = new("Frame", { Size = UDim2.new(1, 0, 1, -depth), Position = UDim2.fromOffset(0, depth),
			BackgroundColor3 = col[3], BorderSizePixel = 0, ZIndex = 21 }, slot)
		corner(edge, UDim.new(0, 10))
		local btn = new("TextButton", { Size = UDim2.new(1, 0, 1, -depth), BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0, AutoButtonColor = false, Text = "", ZIndex = 22 }, slot)
		corner(btn, UDim.new(0, 10))
		new("UIGradient", { Rotation = 90, Color = ColorSequence.new(col[1], col[2]) }, btn)
		new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = label, Font = Enum.Font.FredokaOne,
			TextSize = 19, TextColor3 = Color3.new(1, 1, 1), ZIndex = 23 }, btn)
		local function press(down) btn.Position = UDim2.fromOffset(0, down and depth or 0) end
		btn.MouseButton1Down:Connect(function() press(true) end)
		btn.MouseButton1Up:Connect(function() press(false) end)
		btn.MouseLeave:Connect(function() press(false) end)
		btn.Activated:Connect(function() task.delay(0.08, function() press(false) end) end)
		return btn
	end
	local saveB  = button3D("SAVE",   COL3D.green, 1)
	local resetB = button3D("RESET",  COL3D.grey, 2)
	local closeB = button3D("CANCEL", COL3D.red, 3)

	local function relSize(id)
		local e = work[id]
		return (id == "exit" or id == "ammo") and e.size or e.size / DEFAULT[id].size
	end
	local function paintSelection()
		for id, g in pairs(ghosts) do
			local on = id == selected
			rings[id].Transparency = on and 0 or 1
			tags[id].BackgroundColor3 = on and T.Accent or T.Dark
			g.ZIndex = on and 6 or 3
		end
		if selected then
			local f = math.clamp((relSize(selected) - SIZE_MIN) / (SIZE_MAX - SIZE_MIN), 0, 1)
			sizeFill.Size = UDim2.fromScale(f, 1)
			sizeKnob.Position = UDim2.fromScale(f, 0.5)
			sizeText.Text = math.floor(relSize(selected) * 100 + 0.5) .. "%"
			selText.Text = NAMES[selected]
			selText.TextColor3 = T.White
			sizeRow.Visible, noneText.Visible = true, false
		else
			selText.Text = "No button selected"
			selText.TextColor3 = T.Sub
			sizeRow.Visible, noneText.Visible = false, true
		end
	end

	for _, id in ipairs(ORDER) do
		local g = new("TextButton", { Name = "Ghost_" .. id, Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3 }, bg)
		local face
		if id == "exit" then
			face = new("TextLabel", { Text = "Exit Arena", Font = Enum.Font.FredokaOne, TextScaled = true,
				TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = Color3.fromRGB(230, 60, 70) }, g)
			corner(face, UDim.new(0, 8))
			new("UIPadding", { PaddingLeft = UDim.new(0.1, 0), PaddingRight = UDim.new(0.1, 0),
				PaddingTop = UDim.new(0.2, 0), PaddingBottom = UDim.new(0.2, 0) }, face)
		elseif id == "ammo" then
			face = new("TextLabel", { RichText = true, Font = Enum.Font.FredokaOne, TextScaled = true,
				Text = '30<font color="#B9BCC8"> / 30</font>', TextColor3 = Color3.new(1, 1, 1),
				BackgroundColor3 = Color3.fromRGB(18, 20, 26) }, g)
			corner(face, UDim.new(0.5, 0))
			new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5, Transparency = 0.3,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, face)
			new("UIPadding", { PaddingTop = UDim.new(0.14, 0), PaddingBottom = UDim.new(0.14, 0) }, face)
		elseif ICONS[id] ~= "" then
			face = new("ImageLabel", { BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Image = ICONS[id],
				ImageColor3 = Color3.fromRGB(240, 242, 247), ImageTransparency = 0 }, g)
			corner(face, UDim.new(1, 0))
		else
			face = new("TextLabel", { Text = NAMES[id], Font = Enum.Font.FredokaOne, TextScaled = true,
				BackgroundColor3 = Color3.fromRGB(240, 242, 247), TextColor3 = T.Dark }, g)
			corner(face, UDim.new(1, 0))
		end
		face.Name = "Face"; face.Size = UDim2.fromScale(1, 1); face.Active = false; face.ZIndex = 4
		rings[id] = new("UIStroke", { Name = "Sel", Thickness = 4, Color = T.Accent, Transparency = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, face)
		-- le NOM du bouton, juste au-dessus
		local tag = new("TextLabel", { Name = "Tag", Text = NAMES[id], Font = Enum.Font.FredokaOne, TextSize = tagSize,
			TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = T.Dark, BackgroundTransparency = 0.1,
			AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -4), Size = UDim2.fromOffset(0, tagSize + 6),
			AutomaticSize = Enum.AutomaticSize.X, Active = false, Visible = id ~= "exit", ZIndex = 8 }, g)
		corner(tag, UDim.new(0, 6))
		new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, tag)
		tags[id] = tag
		ghosts[id] = g
		placeGhost(id)
		-- toucher = choisir ; glisser = déplacer (le panneau se cache pendant qu'on glisse)
		g.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
			selected = id; paintSelection()
			local x, y = ghostCenter(id)
			local grab = Vector2.new(input.Position.X, input.Position.Y) - Vector2.new(x, y)
			local start = Vector2.new(input.Position.X, input.Position.Y)
			local moved = false
			local moveConn, endConn
			moveConn = UserInputService.InputChanged:Connect(function(m)
				if m ~= input and not (input.UserInputType == Enum.UserInputType.MouseButton1 and m.UserInputType == Enum.UserInputType.MouseMovement) then return end
				local mp = Vector2.new(m.Position.X, m.Position.Y)
				if not moved and (mp - start).Magnitude < 6 then return end
				moved = true; panel.Visible = false
				local W, H = viewport()
				local w, h = ghostSize(id)
				local p = mp - grab
				local px = math.clamp(p.X, w / 2, W - w / 2)
				local py = math.clamp(p.Y, h / 2, H - h / 2)
				local e = work[id]
				e.a, e.b = fromScreen(e.anchor, px, py)
				e.auto = nil
				placeGhost(id)
			end)
			endConn = UserInputService.InputEnded:Connect(function(m)
				if m == input or (input.UserInputType == Enum.UserInputType.MouseButton1 and m.UserInputType == Enum.UserInputType.MouseButton1) then
					moveConn:Disconnect(); endConn:Disconnect()
					panel.Visible = true
				end
			end)
		end)
	end

	-- curseur de taille
	local function setFromX(x)
		if not selected then return end
		local p, s = track.AbsolutePosition.X, track.AbsoluteSize.X
		local f = math.clamp((x - p) / math.max(1, s), 0, 1)
		local rel = SIZE_MIN + (SIZE_MAX - SIZE_MIN) * f
		rel = math.floor(rel * 20 + 0.5) / 20
		local e = work[selected]
		e.size = (selected == "exit" or selected == "ammo") and rel or rel * DEFAULT[selected].size
		if selected == "ammo" then e.auto = nil end
		placeGhost(selected); paintSelection()
	end
	track.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		setFromX(input.Position.X)
		local moveConn, endConn
		moveConn = UserInputService.InputChanged:Connect(function(m)
			if m == input or m.UserInputType == Enum.UserInputType.MouseMovement then setFromX(m.Position.X) end
		end)
		endConn = UserInputService.InputEnded:Connect(function(m)
			if m == input or m.UserInputType == Enum.UserInputType.MouseButton1 then moveConn:Disconnect(); endConn:Disconnect() end
		end)
	end)

	-- tap dans le vide = désélectionner
	bg.Activated:Connect(function() selected = nil; paintSelection() end)
	paintSelection()
	gui.Parent = PG

	local function finish(saveIt)
		if not editing then return end
		editing = false
		if saveIt then
			if work.ammo.autoWas and work.ammo.auto == nil then
				-- pas bougée et pas redimensionnée → reste « au-dessus de l'inventaire »
				local d = DEFAULT.ammo
				local cx, cy = ammoCenter()
				local a, b = fromScreen("bc", cx, cy)
				if math.abs(work.ammo.a - a) < 0.6 and math.abs(work.ammo.b - b) < 0.6 and math.abs(work.ammo.size - d.size) < 0.001 then
					work.ammo.auto = true
				end
			end
			work.ammo.autoWas = nil
			layout = work
			local s = encode(layout)
			LP:SetAttribute(SETTING, s)
			pcall(function()
				local ev = ReplicatedStorage:FindFirstChild("UpdateSetting")
				if ev then ev:FireServer(SETTING, s) end
			end)
			relayoutAll()
		end
		gui:Destroy()
		for _, g in ipairs(hidden) do if g.Parent then g.Enabled = true end end
		if _G.OpenSettings then task.defer(_G.OpenSettings) end   -- retour dans les Settings
	end
	saveB.Activated:Connect(function() finish(true) end)
	closeB.Activated:Connect(function() finish(false) end)
	resetB.Activated:Connect(function()
		for id, d in pairs(DEFAULT) do work[id] = copy(d) end
		local cx, cy = ammoCenter(DEFAULT.ammo)
		work.ammo.a, work.ammo.b = fromScreen("bc", cx, cy)
		work.ammo.auto, work.ammo.autoWas = true, true
		for id in pairs(ghosts) do placeGhost(id) end
		paintSelection()
	end)
end
_G.OpenPvPButtonEditor = openEditor
