		-- [Fixes130] plus de « RELOAD » rouge au-dessus (le texte devient invisible, le reste ne change pas)
		if ch.Name == "EmptyMagLabel" and ch:IsA("TextLabel") then
			ch.TextTransparency = 1; ch.TextStrokeTransparency = 1
		end
	end)
	local empty = hud:FindFirstChild("EmptyMagLabel")
	if empty and empty:IsA("TextLabel") then empty.TextTransparency = 1; empty.TextStrokeTransparency = 1 end