	corner(card, 12)
	stroke(card, highlight and COL.ACCENT or (isNew and COL.GOLD or Color3.fromRGB(74, 76, 92)),
		(highlight or isNew) and 2 or 1.5)