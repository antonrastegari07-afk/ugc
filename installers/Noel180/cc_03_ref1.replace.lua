		local isSoon = not own and v.soon ~= nil and v.soon[i] == true
		local hs = (i == hammerInfo.i) and v.hammer or nil                 -- [Noel180] 📦 stock du marteau
		local soldOut = hs ~= nil and hs.left == 0 and not hs.mine and not own and not isSoon
		local isNext = v.nextTier == i
