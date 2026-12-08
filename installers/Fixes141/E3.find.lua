local function pickTool(bp)
	if deathTool then
		local t = bp:FindFirstChild(deathTool)
		if t and t:IsA("Tool") then return t end
	end
