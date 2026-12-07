# v130 — Fixes130 : munitions plus discrètes

> ⚠️ **À installer APRÈS la v129.**

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v130.Fixes130)("check")
require(game.ServerStorage.INSTALLERS_v130.Fixes130)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v130.Fixes130)("uninstall")` (ou Ctrl+Z). On revient exactement à la v129.

## Script modifié et pourquoi

| Script | Modif | Pourquoi |
|---|---|---|
| StarterPlayerScripts ▸ **MobilePvPButtons** | F4 : le texte rouge **« RELOAD »** au-dessus du cadre des munitions est rendu invisible. | Pas besoin : à 0, le nombre est déjà rouge, et pendant le rechargement les 3 points s'affichent. |
| (même script) | F2 / F3 : le fond du cadre est plus transparent (0.2 → **0.45**). F5 / F6 / F7 : les chiffres, le « / 30 » et les 3 points sont un peu transparents (**0.2**). | Pour moins gêner la vue. |

Tout ça ne concerne que le **mobile**, comme le reste de ce script. Sur PC, rien ne change. Aucune boucle n'est ajoutée.

## Réglage

En haut de MobilePvPButtons, la ligne `local AMMO_BG_T, AMMO_TEXT_T = 0.45, 0.2` :
- le **1er chiffre** règle la transparence du fond ;
- le **2e chiffre** règle celle du texte.

Avec 0 le cadre est opaque, avec 1 il est invisible.
