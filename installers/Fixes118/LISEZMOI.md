# v118 — Fixes118 (vrai fix des flocons + retouches du présentoir Mk47)

Ça s'installe **par-dessus la v117** (déjà installée dans ton jeu). Ne réinstalle pas la v117.

```lua
require(game.ServerStorage.INSTALLERS_v118.Fixes118)("check")
require(game.ServerStorage.INSTALLERS_v118.Fixes118)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v118.Fixes118)("uninstall")` (ou Ctrl+Z).

## ❄️ PersonalEffects (Settings ▸ Display ▸ Falling Effects)

**Pourquoi le fix de la v117 ne suffisait pas :**
- Le volume où naissent les flocons était **devant toi** et **tournait avec la caméra**.
- En tournant sur toi-même, il balayait tout autour de toi.
- Les flocons restent ~10 s dans le monde : ils s'accumulaient donc autour de toi, de plus en plus.

**Maintenant :**
- Le volume est un carré **centré sur toi**, qui ne tourne jamais.
- Tourner sur soi-même ne change plus rien.
- Il n'avance devant toi que quand tu **cours**, en douceur (≈ 1 s pour suivre un demi-tour).
- Même quantité de neige qu'avant, même apparence.
- Le fix v117 (rafale limitée) reste en place.

## 🏆 KillTopShowcase (présentoir du Mk47)

| Avant | Maintenant | Réglage (CFG) |
|---|---|---|
| arme 5,2 studs | **7 studs**, avec un **contour noir** | `Length`, `Outline` |
| rond au sol 5,5 | **3,4** (particules réduites pareil) | `DiskSize` |
| texte 14 / 20 | **20 / 30** | — |
| texte à 2,3 au-dessus | **3,9** (plus d'espace avec l'arme) | `TextGap` |
| 6 studs devant le panneau | **9 studs** | `Front` |
| hauteur 3,4 | 4,3 (l'arme plus grande ne touche pas le sol) | `Height` |

Le contour est un `Highlight` local, un par présentoir, sans remplissage. Roblox en autorise 31 à la fois par joueur.

## Tests

1. Falling Effects = Snow. Tourne sur toi-même 30 s, à l'arrêt puis en courant en rond : la quantité reste stable.
2. Map PvP, devant le classement des kills : l'arme est plus grosse avec un contour noir, le rond plus petit, le texte plus gros et plus haut, et tout est plus loin du panneau.
