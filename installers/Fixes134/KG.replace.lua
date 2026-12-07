	corner(card, 10)  -- [Fixes134] arrondi des cartes de Settings
	-- [Fixes134] contour seulement pour une publication nouvelle ou ciblée (les autres : comme Settings)
	if highlight or isNew then stroke(card, highlight and COL.ACCENT or COL.GOLD, 1.5, 0.2) end