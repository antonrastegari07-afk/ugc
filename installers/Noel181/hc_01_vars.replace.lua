local bouncing = false
local cancelArmed = nil   -- [N181] rebond armé en l'air en attente du sol (annulé si tu ranges le marteau)
local function airMode()   -- [N181] HAMMER_CONFIG ▸ Bounce ▸ AirBounceMode : "Landing" / "Instant" / "Off"
	local m = B.AirBounceMode
	if m == "Landing" or m == "Instant" or m == "Off" then return m end
	return B.AirBounce == false and "Off" or "Landing"
end
