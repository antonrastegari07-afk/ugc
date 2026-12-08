local TOP = nil
local applyCompact, COMPACT = nil, false   -- [Fixes139] en-tête / bas plus petits sur mobile (défini plus bas)
local function insetY() return math.max(GuiService:GetGuiInset().Y, 36) end
local function topY() return TOP or insetY() end
-- Centré dans la zone sous la barre Roblox (mobile : centré sur tout l'écran, TOP = 0)
local function openPos(opened)
	return UDim2.new(0.5, 0, opened and 0.5 or 0.56, topY() / 2)
end
local function fit()
	local vp = gui.AbsoluteSize
	if vp.X < 2 or vp.Y < 2 then return end
	local compact = IS_TOUCH or vp.Y < 560   -- [Fixes137] + petit écran (téléphone simulé dans Studio)
	if not compact then
		TOP = nil
		uiScale.Scale = math.clamp(math.min((vp.Y - topY() - 20) / D.H, vp.X * C.MaxScreenWidth / D.W,
			C.MaxScale or 1.1), 0.35, 1.3)
		root.Size = UDim2.fromOffset(D.W, D.H)   -- [Fixes139] taille d'origine (grand écran)
	else
		-- [Fixes139] 📱 COMME LE PANNEAU STREAK : toute la hauteur de l'écran (12 px en haut et en bas),
		--   centré. La LARGEUR ne grandit PAS avec la hauteur : elle reste limitée pour ne pas passer sur
		--   les boutons noirs de Roblox (en haut à gauche). Toute la place en plus rallonge la liste.
		local M = 12
		local leftUsed = insetY() * 2.6 + 12   -- menu + chat Roblox (estimation si Roblox ne dit rien)
		local ok, bar = pcall(function() return GuiService.TopbarInset end)
		if ok and typeof(bar) == "Rect" and bar.Min.X > 0 then leftUsed = bar.Min.X end
		local maxW = vp.X * C.MaxScreenWidth / D.W
		local sBefore = math.min((vp.Y - insetY() - 12) / D.H, maxW, C.MaxScale or 1.1)   -- largeur d'avant
		local sClear = (vp.X / 2 - leftUsed - 8) * 2 / D.W                                 -- sans toucher les boutons
		local s = math.min((vp.Y - 2 * M) / D.H, maxW, C.MaxScale or 1.1, math.max(sClear, sBefore * 0.9))
		s = math.clamp(s, 0.35, 1.3)
		TOP = 0
		uiScale.Scale = s
		local h = math.clamp((vp.Y - 2 * M) / s, D.H * 0.5, D.H * 2.2)
		root.Size = UDim2.fromOffset(D.W, math.floor(h))
	end
	if COMPACT ~= compact then
		COMPACT = compact
		if applyCompact then applyCompact(compact) end
	end
	if panelOpen then root.Position = openPos(true) end
end
