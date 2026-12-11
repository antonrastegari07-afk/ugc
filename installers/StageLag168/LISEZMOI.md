# 🔺 v168 — StageLag168 : lag du niveau 96 (pièges à pics) et du niveau 124 (île de fin)

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v168.StageLag168)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v168.StageLag168)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v168.StageLag168)("uninstall")` (ou Ctrl+Z).

**Modifiés :** StarterPlayerScripts ▸ **TrapAnimateClient** + réglages d'objets du Workspace (pics des 4 `spiketrap`, lumières de `Christmas map 2026 end` et des `MovingPlatform`, neige `effectpart`).

## Ce qui causait le lag
- **Niveau 96 (pics)** : quand un piège se déclenchait, **chaque joueur du serveur** (même à l'autre bout de la map) déplaçait ses 42 pièces **à chaque image** pendant 3 s. Il y a 4 pièges, donc jusqu'à 320 pièces. Les 320 pics étaient aussi en détail « Precise » et pris par tous les rayons (caméra, armes…). Si le piège n'était pas chargé, ça faisait une erreur.
- **Niveau 124** : on y voit l'île de fin. Elle a une neige d'environ **1 100 flocons en permanence**, 5 lumières **éteintes (luminosité 0) mais quand même calculées**, et des lumières sur des **plateformes qui bougent** : une lumière qui bouge est recalculée à chaque image.

## Ce qui change
- **Pièges** : même mouvement, mêmes positions, mêmes collisions. Maintenant :
  - un seul déplacement groupé par image ;
  - une seule boucle, qui n'existe que pendant l'animation ;
  - si le piège est à plus de 260 studs de ta caméra (ou pas chargé), il est posé directement à sa place, sans calcul.
- **Pics** : ils ne sont plus pris par les rayons (ils ne touchaient ni ne bloquaient déjà rien) et leur détail passe en « Automatic » (moins de triangles de loin).
- **Île de fin** :
  - les 5 lumières invisibles sont éteintes (aucun changement visible) ;
  - la neige passe de 50 à 25 flocons/s ;
  - les petites lumières des plateformes mobiles (barres néon, qui brillent déjà) sont éteintes.
- Tout est **réversible** : l'ancienne valeur est gardée dans l'attribut `StageLag168` de chaque objet, et la désinstallation remet tout comme avant.

## Testé
Syntaxe OK, aucune nouvelle variable globale, 40 ordres mélangés OK, simulation 10/10 (`python3 installers/StageLag168/test/run.py`) :
- proche = animé ;
- loin = posé directement ;
- pas chargé = aucune erreur ;
- jamais bloqué fermé.
