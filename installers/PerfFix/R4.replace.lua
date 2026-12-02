			if okMask then
				matched += 1
				hits[matched] = e
			end
		end
		-- plus récents d'abord (tri seulement si la sélection est raisonnable : pas de pic CPU)
		if matched <= 5000 then
			table.sort(hits, function(x, y) return (tonumber(x.tl) or 0) > (tonumber(y.tl) or 0) end)
		end
		for i = offset + 1, math.min(matched, offset + 40) do
			local e = hits[i]
			table.insert(out, { u = e.u, n = e.n, d = e.d, m = tonumber(e.m) or 0, s = e.s, t = e.t, tl = e.tl })
		end
