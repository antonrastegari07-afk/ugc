	-- Place la frame en haut
	frame.Position = topPosition
	frame.Visible = true

	-- Descend avec rebond (durée augmentée)
	local tweenInfo = TweenInfo.new(
		1.5, -- Durée augmentée de 1 à 1.5 secondes
		Enum.EasingStyle.Bounce,
		Enum.EasingDirection.Out
	)
