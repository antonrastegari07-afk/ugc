		table.sort(out, function(a, b)
			local ka, kb
			if s == "price_desc" or s == "price_asc" then ka, kb = a.Price or 0, b.Price or 0
