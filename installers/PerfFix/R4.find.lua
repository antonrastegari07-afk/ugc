			if okMask then
				matched += 1
				if matched > offset and #out < 40 then
					table.insert(out, { u = e.u, n = e.n, d = e.d, m = m, s = e.s, t = e.t, tl = e.tl })
				end
			end
		end
