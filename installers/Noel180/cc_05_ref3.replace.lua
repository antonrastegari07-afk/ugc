		c.baseStroke = c.boxStroke.Color
		if i == hammerInfo.i and hammerInfo.stockL then   -- [Noel180] 📦 « X / 3000 LEFT » ou « SOLD OUT »
			local sl = hammerInfo.stockL
			sl.Parent.Visible = hs ~= nil and hs.stock ~= nil and not own and not isSoon
			if sl.Parent.Visible then
				if soldOut then sl.Text = "SOLD OUT"
				elseif hs.left == nil then sl.Text = "LIMITED: " .. H.commas(hs.stock)
				else sl.Text = H.commas(hs.left) .. " / " .. H.commas(hs.stock) .. " LEFT!" end
				sl.TextColor3 = soldOut and Color3.fromRGB(255, 110, 100) or GOLD_HI
			end
		end
	end
	-- ⏩ skip
