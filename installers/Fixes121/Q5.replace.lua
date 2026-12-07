	-- [Fixes121] fenêtre ouverte : la souris sert au menu, pas à la caméra
	if input.UserInputType == Enum.UserInputType.MouseMovement and not IS_TOUCH and not Shared.UIMouseBlocked() then
		local m = hipMult()
