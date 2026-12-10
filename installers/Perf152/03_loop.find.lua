			for _, d in ipairs(workspace:GetDescendants()) do
				if d:IsA("Model") and not npcFx[d] then