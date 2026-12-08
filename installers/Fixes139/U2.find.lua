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
	if not (IS_TOUCH or vp.Y < 560) then   -- [Fixes137] + petit écran (téléphone simulé dans Studio)
		TOP = nil
		uiScale.Scale = math.clamp(math.min((vp.Y - topY() - 20) / D.H, vp.X * C.MaxScreenWidth / D.W,
			C.MaxScale or 1.1), 0.35, 1.3)
	else
		local function scaleFor(top)
			return math.clamp(math.min((vp.Y - top - 12) / D.H, vp.X * C.MaxScreenWidth / D.W, C.MaxScale or 1.1), 0.35, 1.3)
		end
		-- [Fixes137] TOUT EN HAUT (6 px du bord). On reste sous la barre Roblox SEULEMENT si le panneau
		--   toucherait ses boutons (coin haut-gauche). Avant, la vérification refusait presque toujours.
		local top = 6
		local leftUsed = insetY() * 2.6 + 12   -- menu + chat Roblox (estimation si Roblox ne dit rien)
		local ok, bar = pcall(function() return GuiService.TopbarInset end)
		if ok and typeof(bar) == "Rect" and bar.Min.X > 0 then leftUsed = bar.Min.X end
		if vp.X / 2 - D.W * scaleFor(top) / 2 < leftUsed + 6 then top = insetY() end
		TOP = top
		local s = scaleFor(top)
		uiScale.Scale = s
		local h = math.clamp((vp.Y - top - 12) / s, D.H, D.H * 1.6)
		root.Size = UDim2.fromOffset(D.W, math.floor(h))
	end
	if panelOpen then root.Position = openPos(true) end
end
