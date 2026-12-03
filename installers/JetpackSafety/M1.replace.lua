	--  [JetSafe v1] FLY et BOOST = VRAI TAP : le doigt doit COMMENCER sur le
	--  bouton (pas y glisser depuis ailleurs), ne presque pas bouger, et se
	--  relever vite. Un glissé (caméra, joystick) qui passe dessus ne fait rien.
	local function bindTap(btn, onTap, pressLook)
		local TAP_MOVE, TAP_TIME = 18, 0.6   -- px max de déplacement, secondes max
		local tapInput, tapPos, tapT
		local function unpress()
			if pressLook and btn.face.Parent then btn.face.Position = UDim2.fromOffset(0, 0) end
		end
		btn.hit.InputBegan:Connect(function(input)
			local t = input.UserInputType
			if t ~= Enum.UserInputType.Touch and t ~= Enum.UserInputType.MouseButton1 then return end
			if input.UserInputState ~= Enum.UserInputState.Begin then return end   -- glissé arrivé d'ailleurs
			if tapInput then return end
			tapInput, tapPos, tapT = input, Vector2.new(input.Position.X, input.Position.Y), os.clock()
			if pressLook then btn.face.Position = UDim2.fromOffset(0, btn.depth * 0.7) end
			local conn
			conn = input:GetPropertyChangedSignal("UserInputState"):Connect(function()
				local s = input.UserInputState
				if s ~= Enum.UserInputState.End and s ~= Enum.UserInputState.Cancel then return end
				conn:Disconnect()
				if tapInput ~= input then return end
				tapInput = nil
				unpress()
				if s ~= Enum.UserInputState.End then return end
				local p = Vector2.new(input.Position.X, input.Position.Y)
				if (p - tapPos).Magnitude <= TAP_MOVE and os.clock() - tapT <= TAP_TIME then onTap() end
			end)
		end)
		--  sécurité : toucher terminé sans qu'on le voie → on libère
		table.insert(U.conns, UserInputService.InputEnded:Connect(function(input)
			if input == tapInput then
				task.defer(function() if tapInput == input then tapInput = nil; unpress() end end)
			end
		end))
	end
	bindTap(U.mFly, toggleJetpack, false)   -- FLY garde son propre look ON/OFF
	bindHold(U, U.mUp, function() thrustHeld = true end, function() thrustHeld = false end)
	bindHold(U, U.mDown, function() downHeld = true end, function() downHeld = false end)
	bindTap(U.mBoost, tryBoost, true)
