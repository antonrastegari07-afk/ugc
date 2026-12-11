# 📐 v168 — HudTop168 : Current Stage / Skip Obby / Skip Level + roue TOUJOURS en haut

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v168.HudTop168)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v168.HudTop168)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v168.HudTop168)("uninstall")` (ou Ctrl+Z).

**Modifiés :** StarterPlayerScripts ▸ **HudLayoutClient** et **streak + Howtoplay + Settings Buttons**.

## Le problème
Sur certains téléphones, le script trouvait qu'il n'y avait pas assez de place en haut. Il mettait alors le bloc (Current Stage, Skip Obby, Skip Level) et la roue **sous** les boutons du haut.

## Ce qui change
Le bloc reste **toujours en haut**. S'il manque de place, dans cet ordre, et seulement si besoin :
1. il se décale un peu du centre, vers le côté libre ;
2. **How To Play** devient un **bouton rond avec un « ? » blanc** ;
3. le bouton de **série (streak)** devient un **bouton rond avec juste l'icône** ;
4. en dernier recours seulement, il rétrécit un peu.

Les boutons gardent la même fonction (le « ? » ouvre How To Play, le rond de série ouvre la série). Quand l'écran change (rotation, fenêtre PC), tout est recalculé : les boutons redeviennent normaux s'il y a la place.

Seul cas où le bloc passe dessous : un téléphone tenu **en portrait**. Là, il n'y a physiquement pas la place, même avec les boutons ronds.

Petite fenêtre PC : les boutons du haut à gauche peuvent dépasser le milieu de l'écran. Ils sont maintenant bien évités (avant, ils pouvaient être recouverts).

## Testé
Syntaxe OK, aucune nouvelle variable globale, 40 ordres mélangés OK. Simulation sur 14 écrans (`python3 installers/HudTop168/test/run.py <HudLayout.lua> <HudLayoutClient patché>`) :
- iPhone, iPhone SE, Android petit et grand, écran de ton joueur ;
- iPad, tablette, 568×320, portrait ;
- PC 1920×1080, 1366×768, 1024×600, 800×600 ;
- console TV.

Résultat : en haut partout (sauf portrait), aucun chevauchement, rien ne sort de l'écran.
