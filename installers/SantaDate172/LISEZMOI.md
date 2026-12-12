# 🎅 v172 — SantaDate172 : Santa annonce la bonne heure

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v172.SantaDate172)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v172.SantaDate172)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v172.SantaDate172)("uninstall")` (ou Ctrl+Z).
Ensuite : **publie le jeu**.

**Modifié :** ReplicatedStorage ▸ **NPC_DIALOG_CONFIG** (1 retouche, bloc de Santa ▸ `Event`).

## Ce qui change
- Dans le dialogue, Santa disait que l'event commence à **5 h UTC** (minuit à Montréal).
- Il dit maintenant **16 h UTC**, soit **11 h à Montréal**, comme le pass de Noël (installé par ChristmasFix171).
- Chaque joueur voit l'heure dans son propre fuseau horaire.
