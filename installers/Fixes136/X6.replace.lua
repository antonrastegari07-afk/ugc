-- [Fixes136] 🎨 un seul endroit pour le look : "idle" (repos) · "press" (doigt posé) · "on" (activé : ADS, sprint)
--   appuyé / activé = disque de couleur PLEIN + un rond blanc DERRIÈRE le trou → l'icône devient blanche opaque
local function discLook(img, mode, L)
	L = L or skin
	local fill = img.Parent and img.Parent:FindFirstChild("PvPFill")
	if mode == "idle" then
		img.ImageColor3 = DISC.Color
		img.ImageTransparency = math.clamp(L.alpha / 100, 0, 0.85)
		if fill then fill.BackgroundTransparency = 1 end
	else
		img.ImageColor3 = SWATCH[(mode == "on") and L.active or L.press] or SWATCH[1]
		img.ImageTransparency = 0
		if fill then fill.BackgroundColor3 = ICONCOL[L.icon] or ICONCOL[1]; fill.BackgroundTransparency = 0 end
	end
	local ring = img:FindFirstChild("OnRing")
	if ring then ring.Transparency = (L.outline == 1) and 0.1 or 1 end
end
local function hole(btn, id)
	local img = btn:FindFirstChild("PvPHole")
	if not img then
		-- [Fixes136] rond derrière le trou : invisible au repos, plein (blanc) quand on appuie
		local fill = Instance.new("Frame")
		fill.Name = "PvPFill"; fill.Active = false; fill.BorderSizePixel = 0
		fill.AnchorPoint = Vector2.new(0.5, 0.5); fill.Position = UDim2.fromScale(0.5, 0.5)
		fill.Size = UDim2.fromScale(0.9, 0.9); fill.BackgroundTransparency = 1
		fill.BackgroundColor3 = ICONCOL[1]; fill.ZIndex = btn.ZIndex
		local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = fill
		fill.Parent = btn
		img = Instance.new("ImageLabel")
		img.Name = "PvPHole"; img.BackgroundTransparency = 1; img.Active = false
		img.Size = UDim2.fromScale(1, 1); img.ScaleType = Enum.ScaleType.Fit
		img.ZIndex = btn.ZIndex + 1
		local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = img
		-- [Fixes136] contour blanc (option « Outline » de l'éditeur) ; l'état « activé » est le disque bleu ciel
		local s = Instance.new("UIStroke"); s.Name = "OnRing"; s.Thickness = 2; s.Color = OUTLINE_COL
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Transparency = 1; s.Parent = img
		img.Parent = btn
	end
	img.Image = ICONS[id]
	discLook(img, "idle")
	return img
end
-- état visuel : la transparence que les scripts d'origine donnent au fond du bouton (ADS / sprint activés,
-- tir maintenu) + [Fixes136] un doigt posé dessus (pour TOUS les boutons)
local bgV  = setmetatable({}, { __mode = "k" })   -- [bouton] = dernière transparence voulue par son script
local held = setmetatable({}, { __mode = "k" })   -- [bouton] = doigt posé dessus
local function paintState(btn, v)
	if v then bgV[btn] = v end
	local img = btn:FindFirstChild("PvPHole"); if not img then return end
	local id = managed[btn]
	local w = bgV[btn] or 1
	local toggle = (id == "sprint" or id == "ads")
	local mode = "idle"
	if toggle and w < 0.45 then mode = "on"
	elseif held[btn] or (not toggle and w < 0.3) then mode = "press" end
	discLook(img, mode)
end
UserInputService.InputEnded:Connect(function(input)
	for btn, inp in pairs(held) do
		if inp == input then held[btn] = nil; paintState(btn) end
	end
end)

