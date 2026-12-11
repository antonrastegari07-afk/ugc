-- Scanne toutes les partzone* et enregistre leurs apparitionpart (idempotent)
local function scanAll()
	for _, d in ipairs(Workspace:GetDescendants()) do
		if isZonePart(d) then
			for _, child in ipairs(d:GetChildren()) do
				if child:IsA("Model") and child.Name == MODEL_NAME and not models[child] then
					models[child] = buildModel(child)
				end
			end
		end
	end
end

scanAll()
task.spawn(function()
	while true do
		task.wait(RESCAN_INTERVAL)
		scanAll()
	end
end)
