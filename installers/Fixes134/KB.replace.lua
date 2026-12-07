	-- [Fixes134] couleurs des boutons 3D de Settings
	if ST.canOptIn == true then
		recolor3D(opt3D, S3D.blue)
		optIcon.ImageTransparency = 0
	else
		recolor3D(opt3D, S3D.grey)
		optIcon.ImageTransparency = 0.45
	end