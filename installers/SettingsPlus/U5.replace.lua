---------------------------------------------------------------------
-- 🌌 CIEL & ATMOSPHÈRE  [SettingsPlus v1]
--    Remplace Day / Night : « Day » (défaut) et « Night » sont maintenant dans la liste
--    des ciels, avec les ciels Halloween, Noël et AdminAbuse_Skies. 100 % local.
---------------------------------------------------------------------
local envStorage = new("Folder", { Name = "_EnvStorage" }, playerGui)
if XS.Extras then
	pcall(XS.Extras.init, envStorage)
	appliers.SettingSky = function() pcall(XS.Extras.apply, get("SettingSky"), get("SettingAtmo")) end
	appliers.SettingAtmo = appliers.SettingSky
	appliers.SettingSky()
end
