-- [Fixes151] le kill est annoncé par le script de l'ARME. Avant, « show » tournait dans ce script-là : si
--   on mourait pendant que le texte était affiché, l'arme disparaissait avec son minuteur « effacer »
--   → ELIMINATED restait à l'écran pour toujours. Maintenant tout tourne ICI (événement local), et la
--   réapparition efface le texte par sécurité. 0 boucle.
local killEvent = Instance.new("BindableEvent")
killEvent.Event:Connect(function(isMulti)
	if isMulti then hide(0.06) return end   -- DOUBLE KILL prend la place
	if K.OnlyInArena ~= false and player:GetAttribute("InArena") ~= true then return end
	show()
end)
WC.OnKill = function(isMulti) killEvent:Fire(isMulti) end
player.CharacterAdded:Connect(function() hide(0.15) end)