# ⚙️ v167 — SettingsPerf167 : les options « performance » ne font plus laguer

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v167.SettingsPerf167)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v167.SettingsPerf167)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v167.SettingsPerf167)("uninstall")` (ou Ctrl+Z).

**Modifié :** StarterPlayerScripts ▸ **SettingsUI**.

## Le problème
Ce sont surtout les joueurs **sur téléphone** qui mettent le preset **Low**, ou « Player Render Distance », « Hide Other Players' Hats » et « Simple Textures ». Ironie : ces options coûtaient du CPU.
- **Toutes les 0,4 s**, le script **réécrivait** la transparence de **chaque pièce de chaque joueur**, même si rien n'avait changé. Le moteur refaisait donc le travail de rendu à chaque fois.
- Avec « Simple Textures », **chaque objet chargé par le streaming** lançait une petite tâche, même les objets sans texture (soudures, sons, attachments…). Une zone qui se recharge, ce sont **des milliers de tâches d'un coup**.
- Les pièces retirées par le streaming restaient gardées en mémoire par le script : c'était une petite fuite qui grossissait avec le temps de jeu.

## La correction
- La transparence n'est écrite **que si elle change** (même résultat à l'écran).
- « Simple Textures » ne traite plus que les **pièces** et les **SurfaceAppearance** (les seuls objets qu'il modifie vraiment).
- Les listes internes oublient toutes seules les pièces disparues (clés faibles) : il n'y a plus de fuite.

## Testé
Syntaxe OK, aucune nouvelle variable globale, 40 ordres mélangés OK (aussi avec SensDevice164, qui touche le même script).
