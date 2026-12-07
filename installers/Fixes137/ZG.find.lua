			return math.clamp(math.min((vp.Y - top - 16) / D.H, vp.X * C.MaxScreenWidth / D.W, C.MaxScale or 1.1), 0.35, 1.3)
		end
		local top = insetY()
		local ok, bar = pcall(function() return GuiService.TopbarInset end)
		if ok and typeof(bar) == "Rect" and bar.Width > 0 and bar.Height > 0 then
			local half = D.W * scaleFor(8) / 2
			if vp.X / 2 - half >= bar.Min.X + 6 and vp.X / 2 + half <= bar.Max.X - 6 then top = 8 end
		end
		TOP = top
		local s = scaleFor(top)
		uiScale.Scale = s
		local h = math.clamp((vp.Y - top - 16) / s, D.H, D.H * 1.6)
