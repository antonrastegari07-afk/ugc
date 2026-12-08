	char.ChildAdded:Connect(function(c)
		if c:IsA("Tool") then held = c.Name end
	end)
