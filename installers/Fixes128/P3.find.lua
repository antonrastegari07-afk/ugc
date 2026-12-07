RunService.Heartbeat:Connect(function()
	local now = workspace:GetServerTimeNow()
	if phase == "countdown" then
		local remain = endsAt - now
