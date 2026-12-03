local head = title(root, { RichText = true, TextSize = 25, Position = UDim2.fromOffset(18, 8),
	Size = UDim2.new(1, -84, 0, 34), TextScaled = true, ZIndex = 3 })
new("UITextSizeConstraint", { MaxTextSize = 25 }, head)
