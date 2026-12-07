local tool = script.Parent
-- [Fixes123] 🔉 sons de l'arme (équipement, rechargement, culasse…) 35 % moins forts.
--   Une seule fois par arme (attribut), côté serveur → pareil pour tout le monde.
do
	local SCALE = 0.65
	local h = tool:FindFirstChild("Handle")
	if h and not tool:GetAttribute("GA_SoundScaled") then
		tool:SetAttribute("GA_SoundScaled", true)
		for _, s in ipairs(h:GetChildren()) do
			if s:IsA("Sound") then s.Volume = s.Volume * SCALE end
		end
	end
end
