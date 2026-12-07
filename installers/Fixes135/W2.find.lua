local function toScreen(e)
	local W, H = viewport(); local k = H / REF_H
	if e.anchor == "tr" then return W - e.a * k, e.b * k end
	if e.anchor == "bc" then return W / 2 + e.a * k, H - e.b * k end
	return W - e.a * k, H - e.b * k
end