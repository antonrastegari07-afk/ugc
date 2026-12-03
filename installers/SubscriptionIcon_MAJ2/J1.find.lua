-- 🎫 [SubIcon v1] titre plus gros (jusqu'à 2 lignes) + icône ticket en haut à droite
local head = title(root, { RichText = true, TextSize = 30, Position = UDim2.fromOffset(18, 8),
	Size = UDim2.new(1, -158, 0, 60), TextScaled = true, TextWrapped = true, ZIndex = 3 })
new("UITextSizeConstraint", { MaxTextSize = 30 }, head)
