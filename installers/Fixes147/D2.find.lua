		local vs = camera.ViewportSize
		local o = e.refF.AbsolutePosition - root.AbsolutePosition
		local cx = math.floor(vs.X / 2 + o.X + 0.5)
		local cy = math.floor(vs.Y / 2 + o.Y + 0.5)
