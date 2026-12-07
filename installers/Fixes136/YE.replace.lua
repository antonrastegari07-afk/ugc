-- [Fixes136] 📱 MOBILE : le panneau monte dans la barre du haut quand les boutons Roblox (à gauche)
--   ne sont pas dessous (GuiService.TopbarInset = partie LIBRE de la barre), et il devient PLUS HAUT au
--   lieu de rapetisser : l'échelle suit la hauteur, la place en trop agrandit le panneau. PC : inchangé.
local TOP = nil
local function insetY() return math.max(GuiService:GetGuiInset().Y, 36) end
local function topY() return TOP or insetY() end
-- Centré dans la zone sous la barre Roblox
local function openPos(opened)
	return UDim2.new(0.5, 0, opened and 0.5 or 0.56, topY() / 2)
end
local function fit()
	local vp = gui.AbsoluteSize
	if vp.X < 2 or vp.Y < 2 then return end
	if not IS_TOUCH then
		TOP = nil
		uiScale.Scale = math.clamp(math.min((vp.Y - topY() - 20) / D.H, vp.X * C.MaxScreenWidth / D.W,
			C.MaxScale or 1.1), 0.35, 1.3)
	else
		local function scaleFor(top)
			return math.clamp(math.min((vp.Y - top - 16) / D.H, vp.X * C.MaxScreenWidth / D.W, C.MaxScale or 1.1), 0.35, 1.3)
		end
		local top = insetY()
		local ok, bar = pcall(function() return GuiService.TopbarInset end)
		if ok and typeof(bar) == "Rect" and bar.Width > 0 and bar.Height > 0 then
			local half = D.W * scaleFor(8) / 2
			if vp.X / 2 - half >= bar.Min.X + 6 and vp.X / 2 + half <= bar.Max.X - 6 then top = 8 end
		end
		TOP = top
		local s = scaleFor(top)
		uiScale.Scale = s
		local h = math.clamp((vp.Y - top - 16) / s, D.H, D.H * 1.6)
		root.Size = UDim2.fromOffset(D.W, math.floor(h))
	end
	if panelOpen then root.Position = openPos(true) end
end
pcall(function() GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fit) end)
