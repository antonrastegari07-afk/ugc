-- [Fixes142] 🟢 « X Active Players » sous le bouton PvP, FIABLE :
--   • le compte = joueurs EN PvP (attribut InArena du système d'arène) + joueurs dans la zone,
--     recompté à chaque fois (avant : un compteur +1/-1 qui pouvait se décaler) ;
--   • publié dans l'attribut ReplicatedStorage.ActivePvPPlayers : chaque joueur repeint SON texte
--     lui-même, même s'il vient d'arriver ou si son interface a été recréée (avant : texte figé).
local function countActive(leaving)
	local n = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= leaving and (playersInZone[p] or p:GetAttribute("InArena") == true) then n += 1 end
	end
	return n
end
local function updateDisplay(leaving)
	playerCount = countActive(leaving)
	if ReplicatedStorage:GetAttribute("ActivePvPPlayers") ~= playerCount then
		ReplicatedStorage:SetAttribute("ActivePvPPlayers", playerCount)
	end
	local text = playerCount .. " Active Players"
	local color = playerCount == 0
		and Color3.fromRGB(255, 255, 255)
		or Color3.fromRGB(0, 255, 0)
	for _, player in ipairs(Players:GetPlayers()) do
		local pg = player ~= leaving and player:FindFirstChildOfClass("PlayerGui")
		local gui = pg and pg:FindFirstChild("1v1button")
