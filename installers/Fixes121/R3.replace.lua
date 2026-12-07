	task.delay(travel, function()
		if head.Parent then
			-- [Fixes121] flash TOUJOURS sur l'impact, et petit de près (plus de grosse boule)
			arrived = true
			head.CFrame = CFrame.new(endPos)
			local big = (dist > (T.FlashMinDist or 12)) and 0.6 or 0.36
			TweenService:Create(head, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Size = Vector3.one*big*W, Transparency = 1 }):Play()
		end
	end)
