-- [MapSwap164] la recherche complète ne tourne plus chaque seconde : seulement quand la map change ou
--   quand le panneau arrive (streaming). Avant : jusqu'à ~10 000 objets reparcourus CHAQUE SECONDE chez
--   chaque joueur quand la map n'avait pas de panneau (Nuketown, Shipment) ou qu'il n'était pas chargé.
local signSearch = { want = true, pending = false }
local function findSignLabel()
	-- 1) Cache encore valide ?
	if cachedLabel and cachedLabel.Parent and cachedLabel:IsDescendantOf(currentMapFolder) then
		return cachedLabel
	end
	cachedLabel = nil
	if not signSearch.want then return nil end   -- [MapSwap164] rien n'a changé depuis la dernière recherche
	signSearch.want = false
