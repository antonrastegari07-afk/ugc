-- [MapSwap164] plus de boucle permanente :
--   • nouvelle recherche seulement quand la map change ou quand un panneau / texte arrive (streaming) ;
--   • le timer « Resets in » avance 1 fois par seconde SEULEMENT pendant qu'il est affiché.
local function wantSearch()
	signSearch.want = true
	if signSearch.pending then return end
	signSearch.pending = true
	task.delay(0.5, function() signSearch.pending = false; updateSign() end)
end
currentMapFolder.ChildAdded:Connect(wantSearch)
currentMapFolder.DescendantAdded:Connect(function(d)
	if cachedLabel then return end
	if d.Name == SIGN_MODEL_NAME or (d:IsA("TextLabel") and d:FindFirstAncestor(SIGN_MODEL_NAME)) then wantSearch() end
end)
local ticking = false
local function tick()
	if ticking then return end
	local finished = (not state.canKill) or (state.kills >= MAX_KILLS)
	if not (finished and state.resetAt > os.time() and cachedLabel) then return end
	ticking = true
	task.delay(1, function() ticking = false; updateSign(); tick() end)
end
killEvent.OnClientEvent:Connect(function() task.defer(tick) end)
updateSign()
tick()