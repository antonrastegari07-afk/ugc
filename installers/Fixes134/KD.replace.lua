	-- [Fixes134] couleurs des boutons 3D de Settings
	if not ST.eventId or ST.ended then
		recolor3D(notify3D, S3D.grey)
		notifyLbl.Text             = ST.ended and "Event ended" or "No event"
		notifyLbl.TextColor3       = SET.Sub
		notifyIcon.ImageTransparency = 0.6
	elseif ST.rsvped then
		recolor3D(notify3D, S3D.done)
		notifyLbl.Text             = "Notified ✓"
		notifyLbl.TextColor3       = Color3.fromRGB(190, 255, 205)
		notifyIcon.ImageTransparency = 0.25
	else
		recolor3D(notify3D, S3D.green)