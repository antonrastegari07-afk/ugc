-- [Fixes123] 🎯 le viseur de l'arme passe SOUS la fenêtre (il est normalement tout au-dessus) :
--   le joueur voit tout de suite que c'est SA souris qui bouge. Remis en place à la fermeture.
local CROSS_GUIS = { MobileCursorGui = true }
local lowered = {}   -- [ScreenGui] = DisplayOrder d'origine
local function lowerCross()
	for name in pairs(CROSS_GUIS) do
		local g = PG:FindFirstChild(name)
		if g and g:IsA("ScreenGui") and g.DisplayOrder ~= -1 then
			if lowered[g] == nil then lowered[g] = g.DisplayOrder end
			g.DisplayOrder = -1
		end
	end
end
local function restoreCross()
	for g, order in pairs(lowered) do
		if g.Parent then g.DisplayOrder = order end
	end
	table.clear(lowered)
end
local function keepFree()
	if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
	if not UserInputService.MouseIconEnabled then UserInputService.MouseIconEnabled = true end
	lowerCross()   -- viseur recréé (changement d'arme / de vue) : il repasse dessous aussi
end
