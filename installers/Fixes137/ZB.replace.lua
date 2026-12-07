	UserInputService.JumpRequest:Connect(function()
		if sliding and cfg.Slide.CancelOnJump then endSlide("jump") end
	end)
	-- [Fixes137] même annulation pour le bouton SAUT PvP et le bouton slide-saut (ils ne passent pas par JumpRequest)
	WeaponMechanics._jumpCancelSlide = function()
		if sliding and cfg.Slide.CancelOnJump then endSlide("jump") end
	end
	if WeaponSharedState.JumpPressed then
		WeaponSharedState.JumpPressed:Connect(WeaponMechanics._jumpCancelSlide)
	end
