	selfBtn.MouseButton1Click:Connect(function()
		if flying then stopFly() else startFly(); economy.flyArmed = true end   -- [AdminPvP157] F peut le rallumer
		screenFly()
	end)