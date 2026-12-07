local function topY()
	return math.max(GuiService:GetGuiInset().Y, 36)
end
-- Centré dans la zone sous la barre Roblox
local function openPos(opened)
	return UDim2.new(0.5, 0, opened and 0.5 or 0.56, topY() / 2)
end
local function fit()
	local vp = gui.AbsoluteSize
	if vp.X < 2 or vp.Y < 2 then return end
	uiScale.Scale = math.clamp(math.min((vp.Y - topY() - 20) / D.H, vp.X * C.MaxScreenWidth / D.W,
		C.MaxScale or 1.1), 0.35, 1.3)
	if panelOpen then root.Position = openPos(true) end
end
