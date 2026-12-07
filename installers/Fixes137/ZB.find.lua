	UserInputService.JumpRequest:Connect(function()
		if sliding and cfg.Slide.CancelOnJump then endSlide("jump") end
	end)
