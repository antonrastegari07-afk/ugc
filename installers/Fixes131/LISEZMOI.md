# v131 — Fixes131 : cercle d'aide à la visée plus petit

Indépendante des autres versions : elle peut s'installer à n'importe quel moment.

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v131.Fixes131)("check")
require(game.ServerStorage.INSTALLERS_v131.Fixes131)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v131.Fixes131)("uninstall")` (ou Ctrl+Z).

## Script modifié et pourquoi

| Script | Modif | Pourquoi |
|---|---|---|
| WeaponSystem ▸ **WeaponFeelConfig** | G1 : `Assist.SnapRadius` passe de 0.90 à **0.70**. | C'est la taille du **cercle** autour du viseur : si un ennemi est dedans quand tu tires, la balle va sur lui et touche à coup sûr. Le cercle devient environ **22 % plus petit**. |

- Ça s'applique à **tous les appareils** (PC, mobile, console), car ce réglage multiplie le cercle de chacun.
- Rien d'autre ne change :
  - la force de redirection reste la même ;
  - la petite attraction de la caméra sur mobile (le « tracking ») reste la même ;
  - les dégâts et les points ne changent pas.

## Réglage

Dans WeaponFeelConfig ▸ `Assist`, la ligne `SnapRadius = 0.70` :
- **plus bas** = cercle plus petit (0.60 encore plus dur) ;
- **plus haut** = plus facile (0.90 = comme avant).
