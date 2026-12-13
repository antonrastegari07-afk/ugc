local function updatePoints(player, r)
	if not (r.text and r.text.Parent) then return end
	-- [AntiLag184] ⚡ billboard caché (adversaires en arène) : on ne recalcule pas le texte chaque seconde,
	--   il est remis à jour d'un coup quand il réapparaît.
	if r.gui and not r.gui.Enabled and player ~= Players.LocalPlayer then
		r.alDirty = true
		return
	end
