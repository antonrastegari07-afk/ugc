	-- [Fixes117] 🏃 comme le Classic : le bout CÔTÉ CANON suit le bout du canon à chaque image
	--   (tant qu'il n'est pas parti) → plus de traînée décrochée quand on court ou qu'on tourne sur soi-même.
	--   🥔 mode performance : trajet fixe, comme avant.
	if typeof(fromPart) == "Instance" and fromPart:IsA("BasePart") and not VFX.Potato("TracerFollow") then
		local t0 = os.clock()
		local conn
		local function follow()
			if not holder.Parent or not fromPart.Parent then
				if conn then conn:Disconnect(); conn = nil end
				return
			end
			local t = os.clock() - t0
			local s0 = fromPart.Position
			local D = (endPos - s0).Magnitude
			if D < 0.05 then return end
			local hf = math.clamp(t / travel, 0, 1)
			local tf = math.clamp((t - tailDelay) / travel, 0, 1)
			holder.CFrame = CFrame.lookAt(s0, endPos)
			headA.Position = Vector3.new(0, 0, -hf * D)
			tail.Position = Vector3.new(0, 0, -tf * D)
			if hf < 1 and head.Parent then head.CFrame = CFrame.new(holder.CFrame * headA.Position) end
			if tf >= 1 and conn then conn:Disconnect(); conn = nil end
		end
		conn = RunService.RenderStepped:Connect(follow)
		holder.Destroying:Connect(function() if conn then conn:Disconnect(); conn = nil end end)
		follow()
	else
	TweenService:Create(headA, TweenInfo.new(travel, Enum.EasingStyle.Linear),
		{ Position = Vector3.new(0, 0, -dist) }):Play()
	TweenService:Create(head, TweenInfo.new(travel, Enum.EasingStyle.Linear),
		{ CFrame = CFrame.new(endPos) }):Play()
	TweenService:Create(tail,
		TweenInfo.new(travel, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, tailDelay),
		{ Position = Vector3.new(0, 0, -dist) }):Play()
	end
