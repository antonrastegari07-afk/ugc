local function layout()
	local inSub = sub.Visible
	local bottomH = inSub and 0 or 64
	local saveH = saveBar.Visible and 64 or 0
	bottomRow.Visible = not inSub
	tabsRow.Visible = not inSub
	list.Visible = not inSub
	saveBar.Position = UDim2.new(0, 14, 1, -(12 + bottomH))
	list.Size = UDim2.new(1, -28, 1, -(LIST_Y + 12 + bottomH + saveH))
	cover.Size = list.Size
	cover.Visible = (not loaded) and not inSub
	sub.Size = UDim2.new(1, 0, 1, -(58 + saveH))
end
layout()
