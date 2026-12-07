	motor.Parent = arm
	-- [Fixes120] 🔄 bras gauche tourné de 180° sur son propre axe (il était à l'envers).
	--   Fait ici, sur le serveur → tout le monde le voit. Réglage : GunAnimConfig.LeftArmTwistTP
	local torso = char:FindFirstChild("Torso")
	local ls = torso and torso:FindFirstChild("Left Shoulder")
	if ls and ls:IsA("Motor6D") then
		local b = ls:GetAttribute("GA_BaseC1")
		if typeof(b) ~= "CFrame" then b = ls.C1; ls:SetAttribute("GA_BaseC1", b) end
		ls.C1 = CFrame.Angles(0, math.rad(tonumber(Cfg.LeftArmTwistTP) or 180), 0) * b
		lsh = ls
	end
end
