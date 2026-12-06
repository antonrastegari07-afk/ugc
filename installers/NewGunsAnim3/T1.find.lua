		local baseTool = ServerStorage:FindFirstChild(baseName)
		if baseTool and baseTool:IsA("Tool") then return baseTool:Clone() end
