			if type(data[1]) ~= "string" then return end   -- [AntiLag184] nom de son seulement
			local s = Handle:FindFirstChild(data[1]); if s and s:IsA("Sound") then s:Play() end
