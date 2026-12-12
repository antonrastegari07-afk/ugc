			if v.soon and v.soon[i] then break end
			if i == hammerInfo.i and v.hammer and v.hammer.left == 0 and not v.hammer.mine then break end   -- [Noel180] épuisé
			if (C.Robux and C.Robux.SkipCanBuyFinal) ~= false or i < #TIERS then left += 1 end
