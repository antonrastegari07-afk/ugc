		box.TextTruncate = Enum.TextTruncate.AtEnd
		box.ClipsDescendants = true
		box.ClearTextOnFocus = false
		box.ZIndex = 12 ; box.Parent = f
		corner(box, 8) ; stroke(box, C.BORDER_SUBTLE, 1)
		local p = Instance.new("UIPadding")
		p.PaddingLeft = UDim.new(0, 9) ; p.PaddingRight = UDim.new(0, 9)
		p.Parent = box
