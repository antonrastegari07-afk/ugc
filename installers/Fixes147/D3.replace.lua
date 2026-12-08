		for _, t in ipairs(e.ticks) do table.insert(e.lines, t[1]) end
		-- [Fixes147] petit point rouge au centre (au-dessus des fils)
		e.dot = frame("Dot", SCOPE.Dot, 6)
		local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(1, 0); dc.Parent = e.dot
		table.insert(e.lines, e.dot)
