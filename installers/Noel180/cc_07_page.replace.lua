		local soonT = v and v.soon and i and v.soon[i]
		local hs = v and v.hammer                                                       -- [Noel180] 📦 stock
		local soldT = hs ~= nil and hs.left == 0 and not hs.mine and not own and not soonT
		status.Text = own and "✓ You own it!" or soonT and "Coming soon!" or soldT and "SOLD OUT" or
			((v and v.nextTier == i) and "Ready to unlock!" or ("Unlock tiers 1 to " .. tostring((i or 1) - 1) .. " first!"))
			.. ((hs and hs.left and not hs.mine) and ("  ·  " .. H.commas(hs.left) .. " / " .. H.commas(hs.stock) .. " LEFT") or "")
		status.TextColor3 = own and OK_GOLD or soldT and Color3.fromRGB(255, 110, 100) or GOLD_HI
		buySlot.Visible = tier ~= nil and not own and not soonT and not soldT
