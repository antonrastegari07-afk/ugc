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

