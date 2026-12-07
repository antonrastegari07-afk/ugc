# v135 — Fixes135 : boutons PvP toujours dans l'écran + What's New corrigé + plus de « Reloading »

> ✅ **À installer APRÈS la v134** (ordre : v128 → v129 → v130 → v133 → v134 → v135).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v135.Fixes135)("check")
require(game.ServerStorage.INSTALLERS_v135.Fixes135)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v135.Fixes135)("uninstall")` (ou Ctrl+Z). Tout revient exactement comme avant.
Tu peux relancer l'installeur autant de fois que tu veux : il ne crée pas de doublons.

## 1. Boutons PvP qui dépassaient (le saut coupé)

**Pourquoi ce n'était pas pareil que dans l'éditeur de Settings ?** L'éditeur se dessine quand la taille de l'écran est déjà connue. En jeu, les boutons étaient placés **trop tôt** : au démarrage, ou quand l'écran changeait (rotation, appareil simulé dans Studio), Roblox n'avait pas encore recalculé la « zone sûre » de l'écran. Les boutons étaient donc calculés avec la mauvaise taille et poussés vers le bord droit. Le saut, qui est le plus à droite, était coupé.

| Script | Modif | Effet |
|---|---|---|
| StarterPlayerScripts ▸ **MobilePvPButtons** | WB : on attend que la zone sûre ait sa vraie taille, puis on replace **une seule fois** (pas de boucle). | Plus de placement avec la mauvaise taille d'écran. |
| (même script) | W2, W3, W5, W6 : chaque bouton reste **entier** dans l'écran, avec une marge de 4 px, quels que soient l'écran, l'appareil ou ta disposition. Ça vaut aussi pour Exit Arena et les munitions. | Fiable sur téléphone, tablette et dans Studio. |
| (même script) | W4, W7, W8 : le saut et VIEW sont placés directement, sans mesure (leur repère est exactement celui de l'écran). | Plus aucune erreur de mesure possible sur le saut. |
| (même script) | W9, WA : l'éditeur applique **la même limite** que le jeu. | Ce que tu vois dans l'éditeur = ce que tu as en jeu. |

## 2. What's New

| Script | Modif | Pourquoi |
|---|---|---|
| StarterPlayerScripts ▸ **EVENT INFO** | Q1 : le **X blanc** se voit sur le bouton rouge. | Le dégradé rouge colorait aussi le texte du bouton (X rouge sur rouge). Le texte est maintenant à part, au-dessus. |
| (même script) | Q3 à Q6 : comme Settings, le panneau prend **toute la hauteur libre** sous la barre du haut, sur n'importe quel écran, et il est centré sous cette barre. | Il était trop petit en hauteur sur les grands écrans. |
| (même script) | Q2 : le panneau a un nom (`WhatsNewPanel`). | Pour que le système de focus le reconnaisse. |
| StarterGui ▸ UIFocusSystem ▸ **UI_FOCUS_CONFIG** | Q7 : le What's New est une fenêtre comme les autres. | Quand il est ouvert, **le reste de l'UI est caché**, avec le flou, comme pour Settings, le shop, etc. |

## 3. Plus de « Reloading » à côté de la jauge

| Script | Modif |
|---|---|
| WeaponSystem ▸ **WeaponController** | Q8 : `ReloadHUD.Text = false`. Le mot « Reloading » n'apparaît plus à côté de la barre verticale. La jauge reste. |

## Pas encore corrigé : le double contour

Je n'ai pas réussi à savoir **sur quoi** il apparaît (un bouton PvP ? le cadre des munitions ? le What's New ?). Envoie-moi une capture et je le corrige tout de suite.

## Tests

1. **Studio, test mobile** : change d'appareil simulé plusieurs fois. Le saut et les autres boutons restent entiers dans l'écran.
2. Mets un bouton tout au bord dans l'éditeur, puis sauvegarde : en jeu, il est au même endroit, sans être coupé.
3. **What's New** : ouvre-le. Le reste de l'UI disparaît, le panneau prend toute la hauteur et le X blanc est visible.
4. **Recharge** : plus de mot « Reloading » à côté de la jauge.
