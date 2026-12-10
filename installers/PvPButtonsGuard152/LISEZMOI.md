# 📱 v152 — Plus jamais de boutons PvP restés à l'écran

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v152.PvPButtonsGuard152)("check")
require(game.ServerStorage.INSTALLERS_v152.PvPButtonsGuard152)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v152.PvPButtonsGuard152)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.
Les 14 installeurs v152 marchent ensemble **dans n'importe quel ordre** (testé : installer / retirer chacun sans casser les autres).

**Créé :** **StarterPlayerScripts ▸ PvPButtonsGuard152** (LocalScript). Aucun script existant n'est modifié.

Quand le joueur ne tient **aucune arme**, les interfaces d'armes restées à l'écran sont retirées :
- MobileFireGui, MobileReloadGui, MobileViewGui, MobileCursorGui, ChargeBarGui, MobileAimGui, MobileInspectGui ;
- toute interface marquée `WeaponHud`.

**Quand ça vérifie :** 0,4 s, 1,5 s et 4 s après chaque sortie d'arène, arme rangée ou réapparition, et 0,6 s après l'apparition d'un bouton d'arme. Rien d'autre : pas de boucle.
