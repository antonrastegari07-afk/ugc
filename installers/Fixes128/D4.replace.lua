		-- [Fixes128] aperçu des blocs, comme en jeu (en un peu plus petit)
		local pvBlocks = WNB.parse(d.body)
		if pvBlocks then
			WNB.render(box, pvBlocks, 3, 0.72, 12)
		elseif d.body ~= "" then
			local b = Instance.new("TextLabel")
			b.Size = UDim2.new(1, 0, 0, 0)
			b.AutomaticSize = Enum.AutomaticSize.Y
			b.BackgroundTransparency = 1
			b.Font = FONT
			b.Text = d.body