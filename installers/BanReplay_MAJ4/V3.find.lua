		model.Parent = player:WaitForChild("PlayerGui")
		task.delay(300, function() if model.Parent and model.Parent:IsA("PlayerGui") then model:Destroy() end end)
