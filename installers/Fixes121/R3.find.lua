	task.delay(travel, function()
		if head.Parent then
			TweenService:Create(head, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Size = Vector3.one*0.6*W, Transparency = 1 }):Play()
		end
	end)
