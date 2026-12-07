		self.char, self.hum = char, hum
		-- [Fixes120] épaules du perso (3e personne) : C0 d'origine gardé pour y ajouter les mouvements
		self.sh = {}
		do
			local torso = char and char:FindFirstChild("Torso")
			for side, nm in pairs({ R = "Right Shoulder", L = "Left Shoulder" }) do
				local m = torso and torso:FindFirstChild(nm)
				if m and m:IsA("Motor6D") then
					local b = m:GetAttribute("GA_BaseC0")
					if typeof(b) ~= "CFrame" then b = m.C0; m:SetAttribute("GA_BaseC0", b) end
					self.sh[side] = { m = m, base = b }
				end
			end
		end
