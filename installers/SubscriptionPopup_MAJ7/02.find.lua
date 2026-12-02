		-- ✅ [SubPopup v6] abonnement ACTIF : carte verte, un clic ouvre « MY SUBSCRIPTION » (paiements, fin, +1 mois)
		local card = infoRow(GAME_ICONS.owned, "Your " .. x .. " subscription is ACTIVE  •  " .. gold(left(st.active, st.now) .. " left")
			.. '\n<font size="14" color="#D8FFE2">Tap to see my payments, end date, add months  ›</font>',
			nil, n(), T.White, { accent = Color3.fromRGB(30, 150, 70) })
		local hit = new("TextButton", { Position = UDim2.fromOffset(-12, -9), Size = UDim2.new(1, 24, 1, 18),
			BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 5 }, card)
		hit.Activated:Connect(function() showDetails(mult) end)
		hit.MouseEnter:Connect(function() card.BackgroundTransparency = 0.08 end)
		hit.MouseLeave:Connect(function() card.BackgroundTransparency = 0.2 end)
