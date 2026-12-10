	return math.clamp(math.min(vp.X / REF_W, vp.Y / REF_H), MIN_SCALE, MAX_SCALE)
end
local function applyScale() menuScale.Scale = computeFactor() end
