		-- ✅ [SubPopup v5] abonnement ACTIF : carte verte bien visible, un clic pour les détails
		infoRow(GAME_ICONS.owned, "Your " .. x .. " subscription is ACTIVE  •  " .. gold(left(st.active, st.now) .. " left"),
			"Ends on " .. os.date("%d/%m/%Y at %H:%M", st.active) .. ".\nBuy again to add 1 more month (" .. st.days
				.. " days) at the end.\nIt never renews by itself: nothing is charged automatically.",
			n(), T.White, { accent = Color3.fromRGB(30, 150, 70) })
