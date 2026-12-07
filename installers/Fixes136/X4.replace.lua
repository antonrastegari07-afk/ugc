		local e = out[id]
		a, b, sz = tonumber(a), tonumber(b), tonumber(sz)
		if id == "look" and a and b and sz then   -- [Fixes136] look=transparence,contour,couleurs
			skin.alpha = math.clamp(math.floor(a + 0.5), 0, 85)
			skin.outline = (b >= 0.5) and 1 or 0
			local c = math.floor(sz + 0.5)
			local p, ac, ic = math.floor(c / 100) % 10, math.floor(c / 10) % 10, c % 10
			skin.press = SWATCH[p] and p or LOOK_DEF.press
			skin.active = SWATCH[ac] and ac or LOOK_DEF.active
			skin.icon = ICONCOL[ic] and ic or LOOK_DEF.icon
		end
