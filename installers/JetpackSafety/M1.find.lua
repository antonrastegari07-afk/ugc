	U.mFly.hit.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then toggleJetpack() end
	end)
	bindHold(U, U.mUp, function() thrustHeld = true end, function() thrustHeld = false end)
	bindHold(U, U.mDown, function() downHeld = true end, function() downHeld = false end)
	bindHold(U, U.mBoost, tryBoost, function() end)
