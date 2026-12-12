		c.icon.Visible = not own and not isSoon
		if own then
			H.recolor(c.grad, c.edge, COL.green)   -- [Noel178] carte à toi : vert comme Halloween
			H.centerRow(nil, c.priceL, "OWNED", 30, 0, 0)
		elseif isSoon then
