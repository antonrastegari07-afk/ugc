			if not (b.surfaceGui.Parent and b.scroll.Parent and b.part:IsDescendantOf(Workspace)) then
				b.view:destroy()
				b.surfaceGui:Destroy()
				b.billboard:Destroy()
				if b.src and b.src.Parent then b.src.Enabled = true end
				table.remove(boards, i)
			else