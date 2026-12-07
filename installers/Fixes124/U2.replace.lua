		table.sort(out, function(a, b)
			-- [Fixes124] ❤️ « My likes » : mes UGC likés d'abord, puis l'ordre normal du shop
			if s == "my_likes" then
				local la, lb = likedByPlayer[a.AssetId] == true, likedByPlayer[b.AssetId] == true
				if la ~= lb then return la end
				return rank[a] < rank[b]
			end
			local ka, kb
			if s == "price_desc" or s == "price_asc" then ka, kb = a.Price or 0, b.Price or 0
