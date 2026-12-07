local _claimedTouches = setmetatable({}, { __mode = "k" })

function M.ClaimTouch(input)
	if not input then return false end
	if _claimedTouches[input] then return false end
