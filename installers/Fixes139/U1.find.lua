local function setHidden(char, on)
	if on then
		for _, d in ipairs(char:GetDescendants()) do
			if (d:IsA("BasePart") or d:IsA("Decal")) and hiddenParts[d] == nil then
				hiddenParts[d] = d.LocalTransparencyModifier
				d.LocalTransparencyModifier = 1
			end
		end
	else
		for d, v in pairs(hiddenParts) do
			if d.Parent then d.LocalTransparencyModifier = v end
		end
		table.clear(hiddenParts)
	end
end
