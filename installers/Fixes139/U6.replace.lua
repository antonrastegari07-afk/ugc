	if fx and fx:IsA("ScreenGui") and fx.Enabled then fx.Enabled = false ; hiddenGuis[fx] = true end
	holdGuis(pg)   -- [Fixes139] toutes les autres interfaces éteintes pendant l'AFK
	rememberAfk(true)
