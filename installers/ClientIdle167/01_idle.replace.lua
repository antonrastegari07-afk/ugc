RunService.Heartbeat:Connect(function()
	local boosts = getBoosts()
	-- [ClientIdle167] aucun boost et tout est déjà caché : rien à faire cette image
	--   (avant : tableau + tri + texte refaits 60 fois par seconde même sans boost)
	if #boosts == 0 and not container.Visible and not popupVisible then return end
	local now = os.time()
