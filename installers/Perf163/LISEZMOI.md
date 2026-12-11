# ⚡ v163 — Perf163 : un dernier scan de map en boucle supprimé

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v163.Perf163)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v163.Perf163)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v163.Perf163)("uninstall")` (ou Ctrl+Z).
Tu peux le relancer sans risque : il ne crée pas de doublons. Il marche avec tous les autres installeurs (aucun autre ne touche ce script).

**Script modifié :** StarterPlayer ▸ StarterPlayerScripts ▸ **apparition part  obby**

## Le problème
- Ce script fait apparaître les blocs « apparitionpart » des zones « partzone… » quand le joueur s'approche.
- Pour trouver ces zones, il relisait **toute la map toutes les 2 secondes**, chez **chaque joueur**.
  C'est le même défaut que celui corrigé en v152 dans NpcDialog_Client : des dizaines de milliers d'objets lus d'un coup, donc un petit pic de lag régulier, surtout sur mobile.
- Il avait aussi un petit bug : avec le streaming, une pièce qui partait puis revenait pouvait **rester invisible**.

## La correction
- La map est lue **une seule fois** au démarrage.
- Ensuite, tout passe par des **événements** :
  - une nouvelle zone apparaît → elle est prise ;
  - un nouveau model apparaît dans une zone → il est pris ;
  - une pièce arrive plus tard (streaming) → elle est ajoutée ;
  - un model quitte le jeu → il est oublié, puis repris s'il revient.
- La transparence et la taille d'origine de chaque pièce sont gardées. Une pièce qui revient réapparaît donc avec sa vraie taille.
- **Rien ne change dans le jeu** : même distance (20 studs), même animation, même vérification 4 fois par seconde.

## Testé
- **Simulation avec le vrai Luau**, dans une fausse map avec streaming (`test/run.py`) :

  | | Avant | Après |
  |---|---|---|
  | Tests réussis | 6 sur 12 | **12 sur 12** |
  | Scans complets de la map en 100 s | 49 | **0** |

- **Vrai compilateur Luau** : syntaxe OK, désinstallation OK, aucune variable inconnue ajoutée.
