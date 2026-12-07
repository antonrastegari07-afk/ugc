		if not on then
			for g, c in pairs(hidden) do
				if typeof(c) == "RBXScriptConnection" then c:Disconnect() end   -- [Fixes121]
				if g.Parent and g.Enabled == false then g.Enabled = true end
			end
			table.clear(hidden)
			return
		end
