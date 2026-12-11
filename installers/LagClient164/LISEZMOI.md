# 🎒 v164 — LagClient164 : le sac ne se reconstruit plus chaque seconde

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v164.LagClient164)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v164.LagClient164)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v164.LagClient164)("uninstall")` (ou Ctrl+Z).

**Modifiés :** StarterPlayerScripts ▸ CustomBackpack (1 ligne), StarterPlayerScripts ▸ CursorFreeUI (1 ligne).

## Le problème (petit lag en changeant de coil ou en recevant un objet)
- Le serveur ajoute **+1 point chaque seconde** à chaque joueur, avec l'attribut `Points`.
- **CustomBackpack**, la barre des objets, **reconstruisait tout le sac à chaque changement d'attribut**, donc **chaque seconde**.
- Quand tu changes de coil ou reçois un objet du spin, une 2e reconstruction s'ajoutait par-dessus. C'est le petit à-coup.
- **CursorFreeUI** se relançait aussi chaque seconde pour la même raison.

## La correction
- **Le sac** se met à jour seulement quand ça compte :
  - un objet ajouté ou retiré (comme avant) ;
  - l'entrée ou la sortie de l'arène (`InArena`) ;
  - l'écran de mort (`DeathScreen`).
- **CursorFreeUI** ignore `Points`.
- **Aucun changement visible** : le sac et le curseur marchent pareil, juste sans travail inutile.

## Testé
- Vérifié que CustomBackpack ne lit que `InArena` et `DeathScreen` comme attributs, donc rien n'est oublié.
- Syntaxe et désinstallation OK. Les 40 ordres mélangés sont OK.
