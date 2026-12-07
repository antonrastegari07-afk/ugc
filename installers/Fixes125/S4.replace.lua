_G.OpenSettings = function() open() end
-- [Fixes125] une ligne « bouton » ferme le panneau proprement (changements gardés) avant d'ouvrir son écran
XS.closeForAction = function()
	if #diffList() > 0 then save() end
	if panelOpen then reallyClose() end
end