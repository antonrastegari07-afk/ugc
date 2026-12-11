# ❌ v164 — KillMarker164 : effet de kill au curseur plus net

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v164.KillMarker164)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v164.KillMarker164)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v164.KillMarker164)("uninstall")` (ou Ctrl+Z).

**Modifié :** WeaponSystem ▸ WeaponVFX (fonction KillMarker).

## Ce qui change
- C'est le même style, en plus net :
  - **plus de lueur floue**, qui cachait la cible ;
  - 2 anneaux **plus fins** (2 px et 1,5 px) et **plus rapides** (0,2 s au lieu de 0,35 s).
- Sans image réglée (le cas actuel), il n'y a plus d'icône vide qui restait 1,2 s pour rien : l'effet est retiré au bout de 0,5 s. C'est **plus léger**.
- Le son du kill ne change pas.

## Testé
- Syntaxe et désinstallation OK.
