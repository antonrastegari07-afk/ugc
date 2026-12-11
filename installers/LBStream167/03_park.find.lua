				if not (b.surfaceGui and b.surfaceGui.Parent and b.scroll and b.scroll.Parent
					and b.part and b.part:IsDescendantOf(Workspace)) then
					b.view:destroy()
					-- la copie cliquable vit dans le PlayerGui : on la retire aussi
					if b.surfaceGui and b.surfaceGui ~= b.src then b.surfaceGui:Destroy() end
					table.remove(ctx.boards, i)
				end
			end