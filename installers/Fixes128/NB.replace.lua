	-- [Fixes128] Texte en BLOCS (titre, sous-titre, texte, important, liste,
	-- petit, ligne) : chaque bloc a sa police, sa couleur et sa taille.
	local blocks = post.body and WNB.parse(post.body)
	if blocks then
		WNB.render(card, blocks, 5, 1, 74)
	elseif post.body and post.body ~= "" then
		local b = Instance.new("TextLabel")
		b.Size                   = UDim2.new(1, 0, 0, 0)
		b.AutomaticSize          = Enum.AutomaticSize.Y
		b.BackgroundTransparency = 1
		b.FontFace               = WNB.FACES.medium
		b.Text                   = post.body
		b.TextColor3             = COL.TEXT
		b.TextSize               = hasImage and f(16, 18) or f(17, 20)