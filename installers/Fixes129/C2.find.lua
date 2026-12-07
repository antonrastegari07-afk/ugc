local placeButton
function placeButton(btn, id)
	local e = layout[id]; if not (e and btn.Parent) then return end
	local k = K()
	local x, y = toScreen(e)
	local ox, oy = originOf(btn.Parent)
	local d = math.floor(e.size * k + 0.5)
	applying[btn] = true
	btn.AnchorPoint = Vector2.new(0.5, 0.5)
	btn.Size = UDim2.fromOffset(d, d)
	btn.Position = UDim2.fromOffset(math.floor(x - ox + 0.5), math.floor(y - oy + 0.5))
	applying[btn] = nil
	verify(btn, x, y, function() placeButton(btn, id) end)
end
