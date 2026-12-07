-- [Fixes135] écran tourné / redimensionné : on attend que la ZONE SÛRE (refGui) ait sa nouvelle taille.
--   Avant, on replaçait à l'instant où l'écran changeait, avec l'ANCIENNE taille → boutons décalés vers
--   le bord (le saut était coupé). Un seul replacement par changement (pas de boucle).
local relayoutQueued = false
local function screenChanged()
	if relayoutQueued then return end
	relayoutQueued = true
	task.defer(function()
		relayoutQueued = false
		table.clear(tries); table.clear(corr); table.clear(tf)   -- on remesure [Fixes129]
		relayoutAll()
	end)
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(screenChanged)
refGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(screenChanged)
refGui:GetPropertyChangedSignal("AbsolutePosition"):Connect(screenChanged)