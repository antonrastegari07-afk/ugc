	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("Model") and (d:GetAttribute("NoobNPC") or d.Name == "NoobNPC") then