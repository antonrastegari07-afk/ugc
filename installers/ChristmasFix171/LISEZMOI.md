# 🎄 v171 — ChristmasFix171 : pass de Noël prêt pour le lancement

## Installation (avant 11 h !)
```lua
require(game.ServerStorage.INSTALLERS_v171.ChristmasFix171)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v171.ChristmasFix171)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v171.ChristmasFix171)("uninstall")` (ou Ctrl+Z).
Ensuite : **publie le jeu**. Les serveurs déjà ouverts gardent l'ancienne config jusqu'à leur redémarrage.

**Modifié :** ReplicatedStorage ▸ **CHRISTMAS_EVENT_CONFIG** (3 retouches).

## Ce qui change
1. **Coins débloqués** : `MaxBalance` valait **0**.
   - Le serveur plafonnait chaque solde à 0 : aucune quête ni pièce ne rapportait rien.
   - Il vaut maintenant **100 000**, comme Halloween.
2. **Début** : **samedi 12 décembre à 11 h (Montréal)**, soit 16 h UTC.
   - Le compte à rebours des boutiques et de la fenêtre suit tout seul.
   - Fin inchangée : 2 janvier.
3. **Paliers** : ceux d'Halloween, environ **15 % plus chers**.

| Palier | Coût | Récompense |
|---|---|---|
| 1 | 800 | 5 000 points |
| 2 | 1 150 | 1 spin |
| 3 | 1 600 | Boost x2 (30 min) |
| 4 | 1 950 | 10 000 points |
| 5 | 2 300 | 2 spins |
| 6 | 2 550 | Boost x5 (30 min) |
| 7 | 2 900 | 20 000 points |
| 8 | 3 200 | 4 spins |
| 9 | 3 700 | Boost x10 (1 h) |
| 10 | 6 300 | **Shockwave Hammer** (« COMING SOON » jusqu'à son installeur) |

Total : 26 450 coins (Halloween : 20 000).

## Déjà en place (rien à faire)
- Les boutiques **ShopNoel1 / ShopNoel2** ouvrent le pass : le serveur pose le bouton sur leur comptoir.
- Les zones de pièces : Workspace ▸ ChristmasCoinZones.

## Encore à faire
- Les **4 Developer Products** (Skip 1, Skip 3, Skip 5, Nouvelle quête). Sans leurs IDs, les boutons Robux restent cachés.
- Les **quêtes de Santa**, la **pièce de Noël** et le **Shockwave Hammer** : prochains installeurs.
