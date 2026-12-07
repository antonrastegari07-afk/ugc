-- [Fixes134] 🪟 Les boutons PvP passent SOUS les menus : ordre d'affichage 10 au maximum
--   (Settings = 11, les autres fenêtres sont au-dessus). Avant : 20, donc par-dessus Settings.
local CONTROL_ORDER = 10
local CONTROL_GUIS = { MobileFireGui = true, MobileReloadGui = true, MobileAimGui = true,
	MobileViewGui = true, MobileInspectGui = true, ExitArenaGui = true }
local function onGui(g)
	if CONTROL_GUIS[g.Name] and g:IsA("ScreenGui") and g.DisplayOrder > CONTROL_ORDER then
		g.DisplayOrder = CONTROL_ORDER
	end
	if FOREIGN[g.Name] then watchForeignGui(g) end