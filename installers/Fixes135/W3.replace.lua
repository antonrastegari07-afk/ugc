	local d = math.floor(e.size * k + 0.5)
	local x, y = toScreen(e, d, d)   -- [Fixes135] jamais hors de l'écran
	local m = tf[btn.Parent]
	local ox, oy, s
	local same = SAME_AS_REF[btn.Parent]   -- [Fixes135] même repère que refGui → placement direct
	if same then ox, oy, s = 0, 0, 1
	elseif m then ox, oy, s = m.o.X, m.o.Y, m.s else ox, oy = originOf(btn.Parent); s = 1 end