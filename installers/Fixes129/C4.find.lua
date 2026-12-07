	if e.auto then
		local x, y, hw = hotbarRect()
		if x then
			return math.max(x + hw / 2, x + hw - w / 2), y - 6 * k - h / 2, w, h
		end
		local W, H = viewport()
		return W / 2, H - 108 * k, w, h
	end