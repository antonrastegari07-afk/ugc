local function ownsPerm(uid, mult)
	local c = permOwned[uid]
	if c and c[mult] then return true end
