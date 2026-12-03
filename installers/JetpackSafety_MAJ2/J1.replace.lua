	if jb and jb.Visible then
		hiddenJump = jb
		jb.Visible = false
		jb:SetAttribute("JetpackHidden", true)   -- [JetSafe v2] JetpackSafety sait qu'il doit le rendre
