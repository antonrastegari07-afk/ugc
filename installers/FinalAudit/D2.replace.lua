		local model = InsertService:LoadAsset(accessoryId)
		if model and not model:FindFirstChildWhichIsA("Accessory") then tryCache[accessoryId] = false end -- [Audit v1]

