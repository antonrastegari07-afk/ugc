local function buildModel(model: Model)
	local parts = {}
	local center = Vector3.zero
	local n = 0
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			center += d.Position
			n += 1
			parts[#parts + 1] = {
				part = d,
				transp = d.Transparency,
				size = d.Size,
				tween = nil,
			}
			d.Transparency = 1 -- caché au départ (local)
		end
	end
	if n > 0 then
		center /= n
	end
	return { visible = false, parts = parts, center = center }
end

local models: { [Model]: any } = {}
