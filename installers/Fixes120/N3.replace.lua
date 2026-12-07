	if motor then motor:Destroy(); motor = nil end
	grip = nil
	-- [Fixes120] épaule gauche remise exactement comme avant
	if lsh and lsh.Parent then
		local b = lsh:GetAttribute("GA_BaseC1")
		if typeof(b) == "CFrame" then lsh.C1 = b end
	end
	lsh = nil
