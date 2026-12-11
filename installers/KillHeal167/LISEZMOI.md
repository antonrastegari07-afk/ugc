# 💚 v167 — KillHeal167 : soin au kill, effet vert en plein écran aussi sur téléphone

## Installation
Si **KillHeal164** est installé, retire-le d'abord (l'installeur refuse sinon, rien n'est modifié) :
```lua
require(game.ServerStorage.INSTALLERS_v164.KillHeal164)("uninstall")
```
Ensuite :
```lua
require(game.ServerStorage.INSTALLERS_v167.KillHeal167)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v167.KillHeal167)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v167.KillHeal167)("uninstall")` (ou Ctrl+Z).

**Modifiés / créés :**
- **ServerScriptService ▸ CombatSystem ▸ CombatServer** : +75 PV au tueur en arène (jamais au-dessus du max). C'est le **serveur** qui décide.
- **StarterPlayerScripts ▸ KillHealFX** (nouveau) : contour vert + son `SoundService.KillHeal`.

## Ce qui change par rapport à la v164
Sur téléphone, le contour vert était **coupé** par la zone de l'encoche (safe area). Maintenant :
- l'écran de l'effet ignore la zone de l'encoche (`ScreenInsets = None`, `ClipToDeviceSafeArea = false`) ;
- chaque bord vert dépasse de 5 % **hors de l'écran**, et le dégradé commence dehors. On ne voit donc plus de coupure nette.

Rien d'autre ne change : même soin, même son. L'effet ne tourne que pendant le flash (aucune boucle permanente).

## Testé
Syntaxe OK, aucune nouvelle variable globale, 40 ordres d'installation mélangés OK.
