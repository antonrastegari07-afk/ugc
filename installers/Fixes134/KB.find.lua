	if ST.canOptIn == true then
		optBtn.BackgroundColor3   = Color3.fromRGB(52, 96, 150)
		optStroke.Color           = Color3.fromRGB(96, 168, 235)
		optIcon.ImageTransparency = 0
	else
		optBtn.BackgroundColor3   = Color3.fromRGB(44, 44, 54)
		optStroke.Color           = COL.LINE
		optIcon.ImageTransparency = 0.45
	end