	local f = math.clamp(math.min(vp.X / REF_W, vp.Y / REF_H), MIN_SCALE, MAX_SCALE)
	-- [MapVote152] le bouton Exit (à droite) doit rester à l'écran : on compte sa place des DEUX côtés
	--   (panneau toujours centré). Ne réduit QUE si l'écran est trop étroit ; sinon taille identique à avant.
	return math.min(f, vp.X / (REF_W + 2 * (VoteExit.W + VoteExit.GAP)))
end
local function applyScale() menuScale.Scale = computeFactor() end
