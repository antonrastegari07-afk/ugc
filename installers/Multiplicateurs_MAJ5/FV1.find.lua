		sectionLabel(body, order, "⭐ FAVORIS (toucher = profil · ✖ = retirer)")
		local holder = Instance.new("Frame")
		holder.Size = UDim2.new(1, 0, 0, 0)
		holder.AutomaticSize = Enum.AutomaticSize.Y
		holder.BackgroundTransparency = 1
		holder.LayoutOrder = order + 1
		holder.ZIndex = 11
		holder.Parent = body
