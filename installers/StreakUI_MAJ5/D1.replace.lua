	-- 🔴 [StreakUI v7] petit point rouge sur le bouton streak quand une récompense attend d'être réclamée
	--    (même style que la pastille des mises à jour : rouge, contour noir, pulse seulement quand il est visible)
	local rDot = Instance.new("Frame")
	rDot.Name             = "ClaimDot"
	rDot.AnchorPoint      = Vector2.new(1, 0)
	rDot.Position         = UDim2.new(1, 4, 0, -4)
	rDot.Size             = UDim2.fromOffset(f(13, 15), f(13, 15))
	rDot.BackgroundColor3 = Color3.fromRGB(222, 64, 64)
	rDot.BorderSizePixel  = 0
	rDot.Visible          = false
	rDot.ZIndex           = 8
	rDot.Parent           = badge
	Instance.new("UICorner", rDot).CornerRadius = UDim.new(1, 0)
	do
		local s = Instance.new("UIStroke")
		s.Color, s.Thickness, s.Transparency = Color3.new(0, 0, 0), 2, 0.3
		s.Parent = rDot
	end
	local rDotConn
	local function setDot(on)
		on = on == true
		if rDot.Visible == on then return end
		rDot.Visible = on
		if on and not rDotConn then
			local t, base = 0, f(13, 15)
			rDotConn = RunService.Heartbeat:Connect(function(dt)
				t += dt
				local sz = base + (0.5 + 0.5 * math.sin(t * 4)) * 3
				rDot.Size = UDim2.fromOffset(sz, sz)
			end)
		elseif not on and rDotConn then
			rDotConn:Disconnect()
			rDotConn = nil
			rDot.Size = UDim2.fromOffset(f(13, 15), f(13, 15))
		end
	end
	updateClaimButton = function()   -- (local du script : refreshTrack voit la nouvelle version)
		if not okBtn then return end
		claimMode = #claimableList > 0
		paintOk()
		setDot(claimMode)   -- [StreakUI v7]
	end
