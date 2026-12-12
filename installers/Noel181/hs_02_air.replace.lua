	if not grounded(c) then   -- [N181] en l'air : refusé, sauf AirBounceMode = "Instant" (1 fois avant de retoucher le sol)
		local m = B.AirBounceMode or (B.AirBounce == false and "Off" or "Landing")
		if m ~= "Instant" or airUsed[uid] then return false, "air" end
	end
