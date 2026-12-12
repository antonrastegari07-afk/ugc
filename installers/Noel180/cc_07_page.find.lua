		local soonT = v and v.soon and i and v.soon[i]
		status.Text = own and "✓ You own it!" or soonT and "Coming soon!" or
			(v and v.nextTier == i) and "Ready to unlock!" or ("Unlock tiers 1 to " .. tostring((i or 1) - 1) .. " first!")
		status.TextColor3 = own and OK_GOLD or GOLD_HI
		buySlot.Visible = tier ~= nil and not own and not soonT
