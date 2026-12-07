		if ch.Name == "EmptyMagLabel" and ch:IsA("TextLabel") then
			ch.FontFace = FONT; ch.TextSize = 15
		end
	end)
	local empty = hud:FindFirstChild("EmptyMagLabel")
	if empty and empty:IsA("TextLabel") then empty.FontFace = FONT; empty.TextSize = 15 end