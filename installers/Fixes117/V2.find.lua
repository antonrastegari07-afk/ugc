	TweenService:Create(headA, TweenInfo.new(travel, Enum.EasingStyle.Linear),
		{ Position = Vector3.new(0, 0, -dist) }):Play()
	TweenService:Create(head, TweenInfo.new(travel, Enum.EasingStyle.Linear),
		{ CFrame = CFrame.new(endPos) }):Play()
	TweenService:Create(tail,
		TweenInfo.new(travel, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, tailDelay),
		{ Position = Vector3.new(0, 0, -dist) }):Play()
