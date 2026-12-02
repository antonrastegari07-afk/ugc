	----------------------------------------------------- ⏳ ABONNEMENT  [GiftSub v1]
	if cat.id == "subscription" then
		local subs = GIFT_CONFIG.GetItems(cat.id)
		sectionTitle(body, 1, "30 DAYS OF BOOSTED POINTS")
		local grid = makeGrid(body, 2, (IS_MOBILE and 112 or 142) + PH)
		for i, item in ipairs(subs) do
			local owned = ownedState(item)
			makeBigCard(grid, {
				order = i, icon = item.icon, disabled = owned == true,
				priceItem = (not owned) and item or nil,
				title = "x" .. item.mult .. " · 30 days",
				sub = (owned and ownedReason(item)) or ("1 month of x" .. item.mult .. " points"),
				subColor = owned and COLORS.GOLD or COLORS.TEXT_GREY,
				onClick = function()
					giftState.item = item
					giftState.boostGroup = nil
					goTo("message")
				end,
			})
		end
		sectionTitle(body, 3, "WHAT IS A SUBSCRIPTION?")
		local function infoBox(order, title, text)
			local f = Instance.new("Frame")
			f.Size = UDim2.new(1, 0, 0, 0)
			f.AutomaticSize = Enum.AutomaticSize.Y
			f.BackgroundColor3 = COLORS.BG_DARK
			f.BackgroundTransparency = 0.05
			f.BorderSizePixel = 0
			f.LayoutOrder = order
			f.Parent = body
			local cr = Instance.new("UICorner") ; cr.CornerRadius = UDim.new(0, 10) ; cr.Parent = f
			local pd = Instance.new("UIPadding")
			pd.PaddingTop, pd.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
			pd.PaddingLeft, pd.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
			pd.Parent = f
			local ll = Instance.new("UIListLayout") ; ll.Padding = UDim.new(0, 2) ; ll.SortOrder = Enum.SortOrder.LayoutOrder ; ll.Parent = f
			local t1 = makeLabel(f, { text = title, size = UDim2.new(1, 0, 0, 0), color = COLORS.GOLD,
				xAlign = Enum.TextXAlignment.Left, textSize = IS_MOBILE and 13 or 16, wrapped = true })
			t1.AutomaticSize = Enum.AutomaticSize.Y ; t1.LayoutOrder = 1
			local t2 = makeLabel(f, { text = text, size = UDim2.new(1, 0, 0, 0), color = COLORS.TEXT_GREY,
				xAlign = Enum.TextXAlignment.Left, textSize = IS_MOBILE and 11 or 14, wrapped = true })
			t2.AutomaticSize = Enum.AutomaticSize.Y ; t2.LayoutOrder = 2
		end
		infoBox(4, "What they get",
			"x5 or x10 points for 30 days, starting as soon as they receive it. It works in every server, even while they're AFK.")
		infoBox(5, "Already subscribed?",
			"No problem: your gift adds 30 more days at the end of their current month. Nothing is lost.")
		infoBox(6, "Never charged automatically",
			"It's a one-time gift. Nobody is ever charged again when the 30 days end.")
		infoBox(7, "How to resubscribe",
			"When the 30 days end, the boost simply stops. To keep it, they open the Points Shop ▸ x5 or x10 ▸ Subscription, "
				.. "or someone sends them another one from here.")
		infoBox(8, "Already own it forever?",
			"A player who already owns the permanent x5 / x10 pass doesn't need it: it's greyed out, so your Robux are never wasted.")
		return
	end

	------------------------------------------------------------ GRILLE
