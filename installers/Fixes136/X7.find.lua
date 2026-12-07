		local start = btn.BackgroundTransparency
		applying[btn] = true; btn.BackgroundTransparency = 1; applying[btn] = nil
		paintState(btn, start)
