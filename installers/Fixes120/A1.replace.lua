		-- [Fixes120] bras gauche tourné de 180° sur son propre axe (réglage : GunAnimConfig.LeftArmTwistFP)
		local twFP = CFrame.Angles(0, math.rad(tonumber(Config.LeftArmTwistFP) or 180), 0)
		local rmFP = motor("RightArmMotor", root, R, CFrame.new(), Config.BR)
		local lmFP = motor("LeftArmMotor", root, L, CFrame.new(), twFP * Config.BL)
