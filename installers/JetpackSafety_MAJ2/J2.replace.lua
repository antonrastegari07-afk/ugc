	if hiddenJump and hiddenJump.Parent then
		hiddenJump.Visible = true
		hiddenJump:SetAttribute("JetpackHidden", nil)   -- [JetSafe v2]
	end
