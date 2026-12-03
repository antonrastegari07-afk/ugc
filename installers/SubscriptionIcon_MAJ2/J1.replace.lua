-- 🎫 [SubIcon v2] icône ticket À GAUCHE du titre, titre sur UNE seule ligne
local head = title(root, { RichText = true, TextSize = 30, Position = UDim2.fromOffset(84, 10),
	Size = UDim2.new(1, -150, 0, 46), TextScaled = true, TextWrapped = false, ZIndex = 3 })
new("UITextSizeConstraint", { MaxTextSize = 30 }, head)
