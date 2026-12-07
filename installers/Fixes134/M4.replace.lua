-- [Fixes134] 🎮 COMMANDES DE JEU : jamais traitées comme des notifications.
--    Les boutons PvP sont recréés quand on équipe une arme ou qu'on change un réglage :
--    avant, s'ils apparaissaient pendant qu'un menu était ouvert, ils passaient AU-DESSUS
--    du menu. Maintenant ils restent cachés sous le menu, comme le reste du HUD.
C.ControlScreenGuis = {
	"MobileFireGui", "MobileReloadGui", "MobileAimGui", "MobileViewGui", "MobileInspectGui",
	"MobileCursorGui", "MechanicsGui", "PvPJumpGui", "PvPViewGui", "WeaponHud", "ExitArenaGui",
	"ChargeBarGui",
}

C.NotificationNamePatterns = {