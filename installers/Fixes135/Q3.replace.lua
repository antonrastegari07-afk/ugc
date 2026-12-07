-- [Fixes135] 📐 comme Settings : le panneau prend TOUTE la hauteur libre sous la barre du haut,
--   sur n'importe quel écran (avant : hauteur fixe, donc petit sur les grands écrans).
--   L'échelle suit la hauteur (max 1,1 comme Settings) ; s'il reste de la place, le panneau
--   devient plus haut au lieu d'être plus gros. Le texte garde donc toujours une bonne taille.
local TOP_OFF = 0
local function centerPos(yScale)
	return UDim2.new(0.5, 0, yScale or 0.5, TOP_OFF)
end
local function fit()
	local cam = workspace.CurrentCamera
	local vp = (cam and cam.ViewportSize.Y > 1) and cam.ViewportSize or Vector2.new(1280, 720)
	local top = 36
	pcall(function() top = math.max(game:GetService("GuiService"):GetGuiInset().Y, 36) end)
	local availH = math.max(120, vp.Y - top - 20)
	local s = math.clamp(math.min(availH / PH, (vp.X * 0.92) / PW, 1.1), 0.35, 1.1)
	local h = math.clamp(availH / s, PH * 0.6, PH * 1.5)
	scale.Scale = s
	panel.Size = UDim2.new(0, PW, 0, math.floor(h))
	TOP_OFF = math.floor(top / 2)
	if ST.open then panel.Position = centerPos() end
end