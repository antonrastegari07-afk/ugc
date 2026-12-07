		cx, cy = inside(cx, cy, w, h)   -- [Fixes135]
		return cx, cy, w, h
	end
	local cx, cy = toScreen(e, w, h)   -- [Fixes135]