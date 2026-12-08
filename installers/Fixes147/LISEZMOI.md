# v147 — Fixes147 : croix pile sur le tir + point rouge + boutons inutiles cachés

> ✅ **À installer APRÈS la v146** (ordre : … → v145 → v146 → v147).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v147.Fixes147)("check")
require(game.ServerStorage.INSTALLERS_v147.Fixes147)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v147.Fixes147)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.

Un seul script est modifié : **ReplicatedStorage ▸ WeaponSystem ▸ WeaponController**.
Pas de points gagnés ou perdus, aucune boucle, rien de nouveau envoyé au serveur.

## 1. La croix est pile là où la balle part

Sur tes deux captures, l'impact tombe **exactement au centre de l'écran entier**. Dans la v146, la croix était encore quelques pixels trop bas, parce qu'elle était calculée dans le repère « zone sûre » de l'appareil.

La croix est maintenant **au centre de l'écran entier**. Ce calcul est simple et ne bouge jamais.

## 2. Petit point rouge au centre

Un petit point rouge rond s'affiche au milieu de la croix, au-dessus des fils.

Réglages dans la table `SCOPE` : `Dot` (couleur) et `DotSize` (taille, 3 px minimum).

## 3. Boutons d'arme inutiles cachés pendant la lunette

| Bouton | Pendant la lunette |
|---|---|
| Visée | Affiché (on le tient pour viser). |
| Tir | Caché pour le Sniper et le Barrett sur mobile (relâcher la visée tire déjà). Affiché pour les autres armes à lunette. |
| Recharge, inspection, vue (œil) | Cachés. |
| Saut, sprint, glissade, joystick | Affichés. |

Tout revient à la sortie de la lunette, comme les autres interfaces.
