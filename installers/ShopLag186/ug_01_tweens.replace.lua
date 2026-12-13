-- [ShopLag186] ~120 dégradés tournent en boucle (17 s). Avant : même shop fermé, à chaque image.
-- Maintenant : ils tournent seulement quand le shop est ouvert (même rendu une fois ouvert).
local gradTweens186 = {}
ShopFrame:GetPropertyChangedSignal("Visible"):Connect(function()
	local open = ShopFrame.Visible
	for tw in pairs(gradTweens186) do
		if open then tw:Play() else tw:Pause() end
	end
end)

local function attachGradient(targetFrame, isEmpty)
