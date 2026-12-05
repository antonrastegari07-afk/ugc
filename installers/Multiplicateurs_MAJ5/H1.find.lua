		hc.Size = UDim2.new(1, 0, 0, y + chipH + 8)
		local strip = Instance.new("Frame")
		strip.Name = "BoostBadges"
		strip.BackgroundTransparency = 1
		strip.Position = UDim2.new(0, ix, 0, y)
		strip.Size = UDim2.new(1, -ix - 8, 0, chipH)
		strip.ClipsDescendants = true
		strip.ZIndex = 13
		strip.Parent = hc
		local ll = Instance.new("UIListLayout")
		ll.FillDirection = Enum.FillDirection.Horizontal
		ll.SortOrder = Enum.SortOrder.LayoutOrder
		ll.Padding = UDim.new(0, 4)
		ll.Parent = strip
		-- plusieurs lignes si les badges ne tiennent pas (téléphone) : la carte grandit avec
		if pcall(function() ll.Wraps = true end) then
			strip.ClipsDescendants = false
			ll:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				local h = math.max(chipH, math.ceil(ll.AbsoluteContentSize.Y))
				strip.Size = UDim2.new(1, -ix - 8, 0, h)
				if hc.Parent then hc.Size = UDim2.new(1, 0, 0, y + h + 8) end
			end)
		end