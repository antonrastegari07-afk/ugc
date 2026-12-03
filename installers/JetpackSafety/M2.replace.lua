		if t ~= Enum.UserInputType.Touch and t ~= Enum.UserInputType.MouseButton1 then return end
		if input.UserInputState ~= Enum.UserInputState.Begin then return end   -- [JetSafe v1] glissé arrivé d'ailleurs = ignoré
		if active then return end
