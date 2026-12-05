		cells[i] = { lbl = lbl, grad = grad, edge = edge, opt = opt }
		btn.Activated:Connect(function()
			if not loaded then return end
			if opt.owned and not opt.owned(player) then
				note.Text = opt.locked or "Locked."