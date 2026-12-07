# v133 — Fixes133 : munitions plus petites, chiffres sans défilement

> ✅ **À installer APRÈS la v130** (donc l'ordre est v128 → v129 → v130 → v133).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v133.Fixes133)("check")
require(game.ServerStorage.INSTALLERS_v133.Fixes133)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v133.Fixes133)("uninstall")` (ou Ctrl+Z). Tout revient exactement comme avant.
Tu peux relancer l'installeur autant de fois que tu veux : il ne crée pas de doublons.

## Script modifié et pourquoi

| Script | Modif | Pourquoi |
|---|---|---|
| StarterPlayerScripts ▸ **MobilePvPButtons** | J2 : le cadre des munitions passe de 116 × 32 à **98 × 27** (environ 15 % plus petit). Le texte et les 3 points de rechargement rétrécissent avec lui. | Demandé : cadre un peu plus petit. |
| (même script) | J3 : **plus de défilement vertical**. Quand tu tires ou recharges, le nombre change directement, sans glisser vers le haut ou le bas. | Demandé. |
| (même script) | J1 : ajoute `[Fixes133]` dans l'en-tête, pour que l'installeur reconnaisse le script. | Repère d'installation. |

Rien d'autre ne change : la transparence de la v130, le « 0 » en rouge et les 3 points de rechargement restent. Pas de boucle, pas de lag, et rien ne touche aux points.

> ℹ️ Si tu avais agrandi ou réduit les munitions dans l'éditeur (Settings ▸ PVP BUTTONS ▸ EDIT), ton réglage est gardé : il s'applique simplement à la nouvelle taille de base.

## Test

Lance un test sur mobile en PvP, tire puis recharge :
- le cadre est un peu plus petit ;
- les chiffres changent d'un coup, sans animation verticale.
