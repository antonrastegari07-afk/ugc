# 💤 v167 — ClientIdle167 : moins de calcul inutile à chaque image + plus de fuite au streaming

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v167.ClientIdle167)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v167.ClientIdle167)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v167.ClientIdle167)("uninstall")` (ou Ctrl+Z).

**Modifiés :** StarterPlayerScripts ▸ **affichage boost temp**, **test new chcekpoint effects**, **checkpooint sounds**.

## Ce qui change
- **Affichage des boosts temporaires.** Avant, **60 fois par seconde**, il faisait tout ça, même sans aucun boost :
  - créer une liste ;
  - la trier ;
  - refaire le texte « Total ».

  Maintenant, s'il n'y a aucun boost et que tout est déjà caché, il s'arrête tout de suite. Avec un boost actif, rien ne change.
- **Checkpoints (effets + son).** Avec le streaming, un checkpoint qui revient est un **nouvel objet**, et l'ancien restait gardé en mémoire pour rien. Les listes l'oublient maintenant toutes seules (clés faibles). Le comportement est identique.

## Testé
Syntaxe OK, aucune nouvelle variable globale, 40 ordres mélangés OK.
