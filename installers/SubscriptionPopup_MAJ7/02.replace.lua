		-- ✅ [SubPopup v7] abonnement ACTIF : carte verte (ORANGE s'il reste moins de 3 jours), un clic ouvre « MY SUBSCRIPTION »
		local soon = st.active - st.now < 3 * 86400
		local accent = soon and Color3.fromRGB(225, 130, 25) or Color3.fromRGB(30, 150, 70)
		local card = infoRow(soon and GAME_ICONS.active or GAME_ICONS.owned,
			"Your " .. x .. " subscription " .. (soon and "ENDS SOON" or "is ACTIVE") .. "  •  " .. gold(left(st.active, st.now) .. " left")
			.. '\n<font size="14" color="#FFF2D8">' .. (soon and "Tap to renew, see my payments and end date  ›" or "Tap to see my payments, end date, add months  ›") .. '</font>',
			nil, n(), T.White, { accent = accent })
		local hit = new("TextButton", { Position = UDim2.fromOffset(-12, -9), Size = UDim2.new(1, 24, 1, 18),
			BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 5 }, card)
		hit.Activated:Connect(function() showDetails(mult) end)
		hit.MouseEnter:Connect(function() card.BackgroundTransparency = 0.08 end)
		hit.MouseLeave:Connect(function() card.BackgroundTransparency = 0.2 end)
	elseif st.ended or st.hasHist then
		-- 🔁 [SubPopup v7] il a DÉJÀ eu cet abonnement : carte rouge en haut → historique + se réabonner
		local card = infoRow(GAME_ICONS.active,
			"Your " .. x .. " subscription has " .. gold("ENDED") .. (st.ended and ("  •  on " .. os.date("%d/%m/%Y", st.ended)) or "")
			.. '\n<font size="14" color="#FFE0E0">Tap to see my old subscriptions and resubscribe  ›</font>',
			nil, n(), T.White, { accent = Color3.fromRGB(175, 45, 50) })
		local hit = new("TextButton", { Position = UDim2.fromOffset(-12, -9), Size = UDim2.new(1, 24, 1, 18),
			BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 5 }, card)
		hit.Activated:Connect(function() showDetails(mult) end)
		hit.MouseEnter:Connect(function() card.BackgroundTransparency = 0.08 end)
		hit.MouseLeave:Connect(function() card.BackgroundTransparency = 0.2 end)
