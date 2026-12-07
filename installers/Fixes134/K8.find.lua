if not IS_MOBILE then
	closeBtn.MouseEnter:Connect(function()
		TweenService:Create(closeBtn, TweenInfo.new(0.12),
			{ BackgroundColor3 = Color3.fromRGB(238, 78, 82) }):Play()
	end)
	closeBtn.MouseLeave:Connect(function()
		TweenService:Create(closeBtn, TweenInfo.new(0.12),
			{ BackgroundColor3 = Color3.fromRGB(210, 58, 62) }):Play()
	end)
end
