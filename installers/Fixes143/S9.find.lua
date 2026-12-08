			if input.UserInputState == Enum.UserInputState.Cancel then return end
			local pos = Vector2.new(input.Position.X, input.Position.Y)
			local origin, bounds = b.AbsolutePosition, b.AbsoluteSize
