		if vp.X < 2 or vp.Y < 2 then vp = camera.ViewportSize end
		vp = Vector2.new(math.floor(vp.X + 0.5), math.floor(vp.Y + 0.5))   -- [Fixes144] tailles entières (écrans à échelle non entière)
		local c = CursorPosLocal()