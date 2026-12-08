local function updateDisplay()
	local text = playerCount .. " Active Players"
	local color = playerCount == 0
		and Color3.fromRGB(255, 255, 255)
		or Color3.fromRGB(0, 255, 0)
	for _, player in ipairs(Players:GetPlayers()) do
		local gui = player.PlayerGui:FindFirstChild("1v1button")
