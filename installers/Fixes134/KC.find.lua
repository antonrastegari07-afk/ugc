if not IS_MOBILE then
	optBtn.MouseEnter:Connect(function()
		if ST.canOptIn == true then
			TweenService:Create(optBtn, TweenInfo.new(0.12),
				{ BackgroundColor3 = Color3.fromRGB(68, 122, 186) }):Play()
		end
	end)
	optBtn.MouseLeave:Connect(paintOptIn)
end
