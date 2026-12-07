	if not ST.eventId or ST.ended then
		notifyBtn.BackgroundColor3 = Color3.fromRGB(58, 58, 68)
		notifyStroke.Color         = COL.LINE
		notifyLbl.Text             = ST.ended and "Event ended" or "No event"
		notifyLbl.TextColor3       = COL.GREY
		notifyIcon.ImageTransparency = 0.6
	elseif ST.rsvped then
		notifyBtn.BackgroundColor3 = Color3.fromRGB(40, 110, 62)
		notifyStroke.Color         = COL.GREEN_D
		notifyLbl.Text             = "Notified ✓"
		notifyLbl.TextColor3       = Color3.fromRGB(190, 255, 205)
		notifyIcon.ImageTransparency = 0.25
	else
		notifyBtn.BackgroundColor3 = COL.GREEN
		notifyStroke.Color         = COL.GREEN_D