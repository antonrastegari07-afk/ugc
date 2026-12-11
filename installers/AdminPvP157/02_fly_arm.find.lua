	selfBtn.MouseButton1Click:Connect(function()
		if flying then stopFly() else startFly() end
		screenFly()
	end)