		if not on then
			for g in pairs(hidden) do
				if g.Parent and g.Enabled == false then g.Enabled = true end
			end
			table.clear(hidden)
			return
		end
