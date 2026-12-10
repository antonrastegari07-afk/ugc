			local sp2 = Vector2.new(sp.X, sp.Y)
			local d = (sp2 - center).Magnitude
			if d >= bestDist then continue end
