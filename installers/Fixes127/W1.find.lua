-- 📱 MobilePvPButtons — boutons PvP mobile (style « trou ») + saut PvP + munitions + éditeur   [Fixes126]
-- LocalScript (StarterPlayer ▸ StarterPlayerScripts). 100 % LOCAL, MOBILE SEULEMENT (rien sur PC / console).
--
--  • Les boutons des armes (tirer, recharger, ADS, VIEW) et du mouvement (sprint, glissade) gardent LEUR code :
--    ce script change seulement leur LOOK (disque gris, l'icône est un TROU) et leur PLACE / TAILLE.
--  • En PvP (attribut InArena) : un gros bouton SAUT remplace celui de Roblox (maintenir = saute en continu,
--    le double saut marche comme avant) ; la popup d'offres est cachée. Hors PvP : tout redevient comme avant.
--  • Munitions : petite pilule « 30 / 30 » au-dessus de l'inventaire.
--  • Éditeur plein écran (Settings ▸ Combat ▸ Edit PvP Buttons) : touche un bouton, glisse-le, règle sa taille.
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
	OnStroke     = Color3.fromRGB(255, 205, 70),  -- anneau quand c'est ACTIVÉ (sprint, ADS)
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
	exit   = { anchor = "tr", a = 126, b = 122, size = 1.3 },      -- size = échelle du bouton Exit Arena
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
local function viewport()
	local cam = workspace.CurrentCamera
	local v = cam and cam.ViewportSize or Vector2.new(844, 390)
	if v.X < 2 or v.Y < 2 then v = Vector2.new(844, 390) end
	return v.X, v.Y
end
local function K() local _, h = viewport() return h / REF_H end
-- coin haut-gauche (coordonnées ÉCRAN) de l'espace où est placé un objet
local function originOf(parent)
	local inset = GuiService:GetGuiInset()
	local p = parent.AbsolutePosition
	return p.X + inset.X, p.Y + inset.Y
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

local function placeButton(btn, id)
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
local function placeExit()
	if not (exitFrame and exitFrame.Parent) then return end
	local e = layout.exit
	local x, y = toScreen(e)
	local ox, oy = originOf(exitFrame.Parent)
	applying[exitFrame] = true
	exitFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	exitFrame.Position = UDim2.fromOffset(math.floor(x - ox + 0.5), math.floor(y - oy + 0.5))
	applying[exitFrame] = nil
	local sc = exitFrame:FindFirstChild("PvPScale") or Instance.new("UIScale")
	sc.Name = "PvPScale"; sc.Scale = math.clamp(e.size, SIZE_MIN, SIZE_MAX) * math.clamp(K() / 0.66, 0.85, 1.6)
	sc.Parent = exitFrame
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
		local inset = GuiService:GetGuiInset()
		local p = hb.AbsolutePosition + inset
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
local function placeAmmo()
	if not (ammoHud and ammoHud.Parent) then return end
	local cx, cy, w, h = ammoCenter()
	local ox, oy = originOf(ammoHud.Parent)
	applying[ammoHud] = true
	ammoHud.AnchorPoint = Vector2.new(0.5, 0.5)
	ammoHud.Size = UDim2.fromOffset(math.floor(w + 0.5), math.floor(h + 0.5))
	ammoHud.Position = UDim2.fromOffset(math.floor(cx - ox + 0.5), math.floor(cy - oy + 0.5))
	applying[ammoHud] = nil
end
local function styleAmmo(hud)
	ammoHud = hud
	applying[hud] = true
	hud.BackgroundColor3 = Color3.fromRGB(18, 20, 26); hud.BackgroundTransparency = 0.25; hud.BorderSizePixel = 0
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
	txt.Size = UDim2.new(1, -8, 1, -6); txt.Position = UDim2.fromOffset(4, 0)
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
		txt.TextSize = math.floor(hh * 0.68)
		if not cur then txt.Text = s return end
		local red = cur == 0
		txt.Text = string.format('<font color="%s">%d</font><font color="#B9BCC8" size="%d"> / %d</font>',
			red and "#FF4B4B" or "#FFFFFF", cur, math.max(8, math.floor(hh * 0.44)), max)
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
local robloxJump, offers = {}, {}
local function setPvP(state)
	inPvP = state
	jumpGui.Enabled = state
	if not state then stopJump() end
	for _, f in pairs(robloxJump) do f(state) end
	for _, f in pairs(offers) do f(state) end
	if state then placeButton(jumpBtn, "jump") end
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
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(relayoutAll)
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
local function openEditor()
	if editing then return end
	editing = true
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
		if g:IsA("LayerCollector") and g.Enabled then g.Enabled = false; table.insert(hidden, g) end
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "PvPButtonEditor"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true
	gui.DisplayOrder = 1000; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local bg = Instance.new("TextButton")
	bg.Name = "Backdrop"; bg.Text = ""; bg.AutoButtonColor = false; bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(14, 16, 22); bg.BackgroundTransparency = 0.35; bg.Parent = gui

	local function label(parent, props)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1; t.FontFace = FONT; t.TextColor3 = Color3.new(1, 1, 1)
		for k, v in pairs(props) do t[k] = v end
		t.Parent = parent; return t
	end
	local function corner(o, r) local c = Instance.new("UICorner"); c.CornerRadius = r or UDim.new(0, 10); c.Parent = o; return c end

	-- 👻 fantômes des boutons (on bouge ceux-là ; les vrais suivent à la sauvegarde)
	local ghosts, selected = {}, nil
	local function ghostSize(id)
		local e = work[id]; local k = K()
		if id == "exit" then return 70 * e.size * math.clamp(k / 0.66, 0.85, 1.6), 40 * e.size * math.clamp(k / 0.66, 0.85, 1.6) end
		if id == "ammo" then return AMMO_W * k * e.size, AMMO_H * k * e.size end
		local d = e.size * k; return d, d
	end
	local function placeGhost(id)
		local g = ghosts[id]; local e = work[id]
		local w, h = ghostSize(id)
		local x, y = toScreen(e)
		g.Size = UDim2.fromOffset(w, h)
		g.Position = UDim2.fromOffset(x, y)
	end
	local sizeRow, sizeFill, sizeKnob, sizeText, selText
	local function paintSelection()
		for id, g in pairs(ghosts) do
			local st = g:FindFirstChild("Sel")
			if st then st.Transparency = (id == selected) and 0 or 1 end
		end
		if selected then
			local d = DEFAULT[selected]
			local rel = (selected == "exit" or selected == "ammo") and work[selected].size or work[selected].size / d.size
			local f = (rel - SIZE_MIN) / (SIZE_MAX - SIZE_MIN)
			sizeFill.Size = UDim2.fromScale(math.clamp(f, 0, 1), 1)
			sizeKnob.Position = UDim2.fromScale(math.clamp(f, 0, 1), 0.5)
			sizeText.Text = math.floor(rel * 100 + 0.5) .. "%"
			selText.Text = NAMES[selected]
			sizeRow.Visible = true
		else
			selText.Text = "Tap a button"
			sizeRow.Visible = false
		end
	end
	for _, id in ipairs(ORDER) do
		local g
		if id == "exit" then
			g = Instance.new("TextLabel"); g.Text = "Exit Arena"; g.FontFace = FONT; g.TextScaled = true
			g.TextColor3 = Color3.new(1, 1, 1); g.BackgroundColor3 = Color3.fromRGB(225, 55, 65); g.BackgroundTransparency = 0
			corner(g, UDim.new(0.25, 0))
			local p = Instance.new("UIPadding"); p.PaddingLeft = UDim.new(0.1, 0); p.PaddingRight = UDim.new(0.1, 0)
			p.PaddingTop = UDim.new(0.18, 0); p.PaddingBottom = UDim.new(0.18, 0); p.Parent = g
		elseif id == "ammo" then
			g = Instance.new("TextLabel"); g.RichText = true; g.FontFace = FONT; g.TextScaled = true
			g.Text = '30<font color="#B9BCC8"> / 30</font>'; g.TextColor3 = Color3.new(1, 1, 1)
			g.BackgroundColor3 = Color3.fromRGB(18, 20, 26); g.BackgroundTransparency = 0.2
			corner(g, UDim.new(0.5, 0))
		else
			g = Instance.new("ImageLabel"); g.BackgroundTransparency = 1; g.ScaleType = Enum.ScaleType.Fit
			g.Image = ICONS[id] ~= "" and ICONS[id] or ""; g.ImageColor3 = DISC.Color; g.ImageTransparency = 0.15
			if ICONS[id] == "" then g.BackgroundTransparency = 0.4; g.BackgroundColor3 = Color3.new(0, 0, 0) end
			corner(g, UDim.new(1, 0))
		end
		g.Name = "Ghost_" .. id; g.AnchorPoint = Vector2.new(0.5, 0.5); g.Active = true; g.ZIndex = 3
		local st = Instance.new("UIStroke"); st.Name = "Sel"; st.Thickness = 3; st.Color = DISC.OnStroke
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; st.Transparency = 1; st.Parent = g
		g.Parent = bg
		ghosts[id] = g
		placeGhost(id)
		-- toucher = sélectionner ; glisser = déplacer
		g.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
			selected = id; paintSelection()
			local x, y = toScreen(work[id])
			local grab = Vector2.new(input.Position.X, input.Position.Y) - Vector2.new(x, y)
			local moveConn, endConn
			moveConn = UserInputService.InputChanged:Connect(function(m)
				if m ~= input and not (input.UserInputType == Enum.UserInputType.MouseButton1 and m.UserInputType == Enum.UserInputType.MouseMovement) then return end
				local W, H = viewport()
				local w, h = ghostSize(id)
				local p = Vector2.new(m.Position.X, m.Position.Y) - grab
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
				end
			end)
		end)
	end

	-- 🧰 panneau (à gauche, là où il n'y a pas de bouton PvP)
	local panel = Instance.new("Frame")
	panel.Name = "Panel"; panel.AnchorPoint = Vector2.new(0, 0.5); panel.Position = UDim2.new(0.03, 0, 0.55, 0)
	panel.Size = UDim2.new(0.36, 0, 0.6, 0); panel.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
	panel.BackgroundTransparency = 0; panel.ZIndex = 5; panel.Parent = bg
	corner(panel, UDim.new(0, 14))
	local ps = Instance.new("UIStroke"); ps.Color = Color3.fromRGB(55, 145, 240); ps.Thickness = 2; ps.Parent = panel
	local pad = Instance.new("UIPadding"); pad.PaddingTop = UDim.new(0.05, 0); pad.PaddingBottom = UDim.new(0.05, 0)
	pad.PaddingLeft = UDim.new(0.05, 0); pad.PaddingRight = UDim.new(0.05, 0); pad.Parent = panel
	local list = Instance.new("UIListLayout"); list.Padding = UDim.new(0.03, 0); list.SortOrder = Enum.SortOrder.LayoutOrder
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center; list.Parent = panel
	label(panel, { Text = "EDIT PvP BUTTONS", TextScaled = true, Size = UDim2.new(1, 0, 0.14, 0), LayoutOrder = 1, ZIndex = 6 })
	label(panel, { Text = "Tap a button, then drag it.", TextScaled = true, TextColor3 = Color3.fromRGB(185, 190, 205),
		Size = UDim2.new(1, 0, 0.09, 0), LayoutOrder = 2, ZIndex = 6 })
	selText = label(panel, { Text = "Tap a button", TextScaled = true, TextColor3 = DISC.OnStroke,
		Size = UDim2.new(1, 0, 0.11, 0), LayoutOrder = 3, ZIndex = 6 })

	-- curseur de taille
	sizeRow = Instance.new("Frame"); sizeRow.BackgroundTransparency = 1; sizeRow.Size = UDim2.new(1, 0, 0.16, 0)
	sizeRow.LayoutOrder = 4; sizeRow.ZIndex = 6; sizeRow.Visible = false; sizeRow.Parent = panel
	label(sizeRow, { Text = "Size", TextScaled = true, Size = UDim2.new(0.22, 0, 0.7, 0), Position = UDim2.fromScale(0, 0.15),
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6 })
	local track = Instance.new("TextButton"); track.Text = ""; track.AutoButtonColor = false
	track.AnchorPoint = Vector2.new(0, 0.5); track.Position = UDim2.fromScale(0.25, 0.5); track.Size = UDim2.new(0.52, 0, 0.22, 0)
	track.BackgroundColor3 = Color3.fromRGB(58, 62, 78); track.ZIndex = 6; track.Parent = sizeRow
	corner(track, UDim.new(1, 0))
	sizeFill = Instance.new("Frame"); sizeFill.BackgroundColor3 = Color3.fromRGB(55, 145, 240); sizeFill.BorderSizePixel = 0
	sizeFill.ZIndex = 7; sizeFill.Parent = track; corner(sizeFill, UDim.new(1, 0))
	sizeKnob = Instance.new("Frame"); sizeKnob.AnchorPoint = Vector2.new(0.5, 0.5); sizeKnob.SizeConstraint = Enum.SizeConstraint.RelativeYY
	sizeKnob.Size = UDim2.fromScale(2.4, 2.4); sizeKnob.BackgroundColor3 = Color3.new(1, 1, 1); sizeKnob.ZIndex = 8
	sizeKnob.Parent = track; corner(sizeKnob, UDim.new(1, 0))
	sizeText = label(sizeRow, { Text = "100%", TextScaled = true, Size = UDim2.new(0.2, 0, 0.7, 0), Position = UDim2.fromScale(0.8, 0.15), ZIndex = 6 })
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

	-- boutons Save / Reset / Cancel
	local row = Instance.new("Frame"); row.BackgroundTransparency = 1; row.Size = UDim2.new(1, 0, 0.2, 0)
	row.LayoutOrder = 5; row.ZIndex = 6; row.Parent = panel
	local rl = Instance.new("UIListLayout"); rl.FillDirection = Enum.FillDirection.Horizontal; rl.Padding = UDim.new(0.04, 0)
	rl.HorizontalAlignment = Enum.HorizontalAlignment.Center; rl.Parent = row
	local function pill(text, color, order)
		local b = Instance.new("TextButton"); b.Text = text; b.FontFace = FONT; b.TextScaled = true
		b.TextColor3 = Color3.new(1, 1, 1); b.BackgroundColor3 = color; b.AutoButtonColor = true
		b.Size = UDim2.new(0.3, 0, 1, 0); b.LayoutOrder = order; b.ZIndex = 7; b.Parent = row
		corner(b, UDim.new(0.3, 0))
		local p = Instance.new("UIPadding"); p.PaddingTop = UDim.new(0.22, 0); p.PaddingBottom = UDim.new(0.22, 0)
		p.PaddingLeft = UDim.new(0.08, 0); p.PaddingRight = UDim.new(0.08, 0); p.Parent = b
		return b
	end
	local saveB  = pill("Save",   Color3.fromRGB(40, 185, 80), 1)
	local resetB = pill("Reset",  Color3.fromRGB(88, 94, 112), 2)
	local closeB = pill("Cancel", Color3.fromRGB(230, 60, 60), 3)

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
