local function initBoard(part)
	local src = part:FindFirstChildOfClass("SurfaceGui")
	if not src then return end
	for _, b in ipairs(boards) do
		if b.part == part then return end
	end
