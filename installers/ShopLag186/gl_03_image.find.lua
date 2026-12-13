	imageLabel:GetPropertyChangedSignal("Image"):Connect(function()
		if CONFIG.glowMode == "image" then buildGlow() end
	end)
