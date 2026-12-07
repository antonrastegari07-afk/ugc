	local x, y = toScreen(e)
	local d = math.floor(e.size * k + 0.5)
	local m = tf[btn.Parent]
	local ox, oy, s
	if m then ox, oy, s = m.o.X, m.o.Y, m.s else ox, oy = originOf(btn.Parent); s = 1 end