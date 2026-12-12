		c.icon.Visible = not own and not isSoon and not soldOut
		if own then
			H.recolor(c.grad, c.edge, COL.green)   -- [Noel178] carte à toi : vert comme Halloween
			H.centerRow(nil, c.priceL, "OWNED", 30, 0, 0)
		elseif soldOut then                        -- [Noel180]
			H.recolor(c.grad, c.edge, COL.dark)
			H.centerRow(nil, c.priceL, "SOLD OUT", 30, 0, 0)
		elseif isSoon then
