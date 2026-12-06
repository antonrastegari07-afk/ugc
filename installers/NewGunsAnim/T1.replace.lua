		local baseTool = ServerStorage:FindFirstChild(baseName)
		if not baseTool then   -- [NewGunsAnim v1] les nouvelles armes sont dans ServerStorage ▸ NewGuns
			local ng = ServerStorage:FindFirstChild("NewGuns")
			baseTool = ng and ng:FindFirstChild(baseName)
		end
		if baseTool and baseTool:IsA("Tool") then return baseTool:Clone() end
