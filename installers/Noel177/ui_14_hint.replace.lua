local rewardsDot = makeDot(tabBtns.Rewards.slot, "RewardsDot")

-- [Noel177] 👉 petite flèche vers le marteau (comme la faux) : disparaît dès que tu l'as vu
do
	local hb = new("TextButton", { Name = "HammerHint", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0, 26 + 6 + IMG_H / 2),
		Size = UDim2.fromOffset(54, 54), BackgroundColor3 = Color3.fromRGB(30, 6, 10), BackgroundTransparency = 0.1, Text = "",
		AutoButtonColor = false, Visible = false, ZIndex = 12 }, rewardsPage)
	corner(hb, 27)
	stroke(hb, GOLD, 2.5)
	local a = label(hb, { Text = "▶", TextSize = 26, TextColor3 = GOLD_HI, Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(2, 0), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 13 })
	H.tstroke(a, 1.5)
	local cap = label(hb, { Text = "HAMMER", TextSize = 13, TextColor3 = GOLD_HI, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 2), Size = UDim2.fromOffset(80, 16), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 13 })
	H.tstroke(cap, 1.4)
	hammerInfo.hint = hb
	function hammerInfo.inView()
		local c = hammerInfo.i and cards[hammerInfo.i]
		if not c then return true end
		local ok, res = pcall(function()
			local cx = c.box.AbsolutePosition.X + c.box.AbsoluteSize.X * 0.6
			return c.box.AbsoluteSize.X > 1 and cx <= strip.AbsolutePosition.X + strip.AbsoluteSize.X
		end)
		return ok and res == true
	end
	hb.Activated:Connect(function()
		sound("Open", 0.3)
		pcall(function()
			tween(strip, 0.6, { CanvasPosition = Vector2.new(math.max(strip.AbsoluteCanvasSize.X, 4000), 0) }, Enum.EasingStyle.Quad)
		end)
		hammerInfo.hintDone = true
		hb.Visible = false
	end)
	strip:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if hb.Visible and hammerInfo.inView() then hammerInfo.hintDone = true hb.Visible = false end
	end)
end
