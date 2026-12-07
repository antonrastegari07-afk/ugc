--════════════════════════════════════════════════════════════════════════════
-- [Fixes134] 🎨 STYLE DU PANNEAU SETTINGS
--  Mêmes couleurs, mêmes polices et mêmes boutons 3D que Settings (SettingsUI).
--  Les valeurs viennent de WeaponSystem ▸ CombatSettings.Style (celles de Settings).
--════════════════════════════════════════════════════════════════════════════
local SET = {
	Dark  = Color3.fromRGB(9, 11, 16),       -- fond du panneau Settings
	White = Color3.fromRGB(255, 255, 255),
	Sub   = Color3.fromRGB(165, 175, 192),   -- texte gris de Settings
}
local SF = {
	Heavy  = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold),
	Bold   = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold),
	Medium = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium),
}
local S3D = {   -- dessus, dessous, socle : les couleurs des boutons de Settings
	green = { Color3.fromRGB(40, 185, 80),  Color3.fromRGB(12, 115, 42), Color3.fromRGB(8, 65, 25) },
	done  = { Color3.fromRGB(30, 140, 64),  Color3.fromRGB(10, 88, 34),  Color3.fromRGB(6, 48, 18) },
	red   = { Color3.fromRGB(245, 70, 65),  Color3.fromRGB(180, 25, 35), Color3.fromRGB(105, 12, 22) },
	blue  = { Color3.fromRGB(55, 145, 240), Color3.fromRGB(20, 85, 180), Color3.fromRGB(12, 48, 110) },
	grey  = { Color3.fromRGB(88, 94, 112),  Color3.fromRGB(50, 54, 68),  Color3.fromRGB(28, 30, 40) },
}
-- Transforme un bouton plat en bouton 3D de Settings : socle fixe + face en dégradé
-- qui s'enfonce quand on appuie. Le bouton garde ses clics, son icône et son texte.
local function make3D(btn, col)
	local depth, radius = 4, 10
	local slot = Instance.new("Frame")
	slot.Name = btn.Name .. "_3D"
	slot.AnchorPoint, slot.Position, slot.Size = btn.AnchorPoint, btn.Position, btn.Size
	slot.BackgroundTransparency = 1
	slot.ZIndex = btn.ZIndex
	slot.Visible = btn.Visible
	slot.Parent = btn.Parent
	local edge = Instance.new("Frame")
	edge.Name = "Edge"
	edge.Size = UDim2.new(1, 0, 1, -depth)
	edge.Position = UDim2.fromOffset(0, depth)
	edge.BackgroundColor3 = col[3]
	edge.BorderSizePixel = 0
	edge.ZIndex = btn.ZIndex - 1
	edge.Parent = slot
	corner(edge, radius)
	for _, ch in ipairs(btn:GetChildren()) do
		if ch:IsA("UIStroke") then ch.Enabled = false
		elseif ch:IsA("UICorner") then ch.CornerRadius = UDim.new(0, radius) end
	end
	btn.AnchorPoint = Vector2.new(0, 0)
	btn.Position = UDim2.fromOffset(0, 0)
	btn.Size = UDim2.new(1, 0, 1, -depth)
	btn.BackgroundColor3 = Color3.new(1, 1, 1)
	btn.Parent = slot
	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new(col[1], col[2])
	grad.Parent = btn
	local function press(down) btn.Position = UDim2.fromOffset(0, down and depth or 0) end
	btn.MouseButton1Down:Connect(function() press(true) end)
	btn.MouseButton1Up:Connect(function() press(false) end)
	btn.MouseLeave:Connect(function() press(false) end)
	btn.Activated:Connect(function() task.delay(0.08, function() press(false) end) end)
	-- le script cache parfois le bouton (Visible) : le socle suit
	btn:GetPropertyChangedSignal("Visible"):Connect(function() slot.Visible = btn.Visible end)
	return { grad = grad, edge = edge, slot = slot }
end
local function recolor3D(b, col)
	b.grad.Color = ColorSequence.new(col[1], col[2])
	b.edge.BackgroundColor3 = col[3]
end

local MONTHS = { "Jan", "Feb", "Mar", "Apr", "May", "Jun",