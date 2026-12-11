# 🎮 v168 — HotbarKeys168 : chiffres de l'inventaire sur PC + LB / RB sur manette

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v168.HotbarKeys168)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v168.HotbarKeys168)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v168.HotbarKeys168)("uninstall")` (ou Ctrl+Z).

**Modifiés :** StarterPlayerScripts ▸ **CustomBackpack**.

## Ce qui change
- **PC (clavier / souris)** : le chiffre de la touche (1, 2, … 0) est bien visible en haut à gauche de chaque case de la barre d'armes.
- **Mobile** : pas de chiffre (on touche la case directement).
- **Manette** : un badge **LB** à gauche de la barre et **RB** à droite (L1 / R1 sur PlayStation : la vraie icône de ta manette quand Roblox la donne). Ce sont les touches qui changent d'arme (déjà réglées dans CombatSettings).
- Ça change tout seul quand tu passes du clavier à la manette ou au tactile (par événement, aucune boucle).

## Testé
Syntaxe OK, aucune nouvelle variable globale, 40 ordres mélangés OK, simulation 9/9 (`python3 installers/HotbarKeys168/test/run.py`).
