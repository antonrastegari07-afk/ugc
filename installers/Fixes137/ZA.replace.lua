			or (slideTouch and input == slideTouch) then
			slideKeyHeld = false; slideTouch = nil
		end
		if slideJumpInput and input == slideJumpInput then   -- [Fixes137] fin du saut par le bouton slide
			slideJumpInput = nil
			RunService:UnbindFromRenderStep("WeaponMechSlideBtnJump")
			if slideBtn then slideBtn:SetAttribute("SlideJump", nil) end
		end
