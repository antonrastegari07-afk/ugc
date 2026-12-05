					Fav.toggle(e.u, e.n, e.d, function(ok, m) toast(m, ok) ; fill() end)
				end)
			end
		end
		paintToggle()
		if holder.Visible then fill() end   -- [MultiReg v5]
	end
