		e.rim, e.rimS = ring("Rim", 3)      -- fin liseré du bord
		-- [Fixes149] cache noir du verre (le « clignement » quand l'œil arrive / repart)
		e.cover = frame("Cover", black, 7)
		local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(1, 0); cc.Parent = e.cover
