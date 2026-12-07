if not IS_MOBILE then
	notifyBtn.MouseEnter:Connect(function()
		if ST.eventId and not ST.ended and not ST.rsvped then
			TweenService:Create(notifyBtn, TweenInfo.new(0.12),
				{ BackgroundColor3 = Color3.fromRGB(72, 218, 118) }):Play()
		end
	end)
	notifyBtn.MouseLeave:Connect(paintNotify)
end
