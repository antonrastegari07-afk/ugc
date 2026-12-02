local function displayPrice(basePrice)
	if not basePrice then return "" end
	if hasPremium() then
		return tostring(math.ceil(basePrice * 0.9))
	end
	return tostring(basePrice)
end
