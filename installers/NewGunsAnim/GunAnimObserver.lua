-- [NewGunsAnim v1] 👀 Armes animées des AUTRES joueurs : sons (chargeur, levier, culasse)
-- et chargeur lâché, calés sur les repères de LEURS animations 3e personne.
-- Ne fait rien tant que personne ne tient une des 3 armes animées. Aucun réseau.
local RS = game:GetService("ReplicatedStorage")
local ok, GA = pcall(function()
	return require(RS:WaitForChild("WeaponSystem"):WaitForChild("GunAnimator", 30))
end)
if ok and type(GA) == "table" and GA.StartObserver then
	GA.StartObserver()
end
