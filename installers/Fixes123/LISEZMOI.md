# v123 — Fixes123 (sons des nouvelles armes + viseur sous les fenêtres)

## Installation (après la v122)

```lua
require(game.ServerStorage.INSTALLERS_v123.Fixes123)("check")
require(game.ServerStorage.INSTALLERS_v123.Fixes123)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v123.Fixes123)("uninstall")` (ou Ctrl+Z).

## Scripts modifiés et pourquoi

| Script | Modif | Pourquoi |
|---|---|---|
| ServerStorage ▸ NewGuns ▸ Mk47 / Honeybadger / Barrett ▸ **Stats** | Son de tir × 0,65 (-35 %) | Sons trop forts |
| ServerStorage ▸ NewGuns ▸ Mk47 / Honeybadger / Barrett ▸ **GunWeld** | Les sons du Handle (équipement, rechargement, culasse, chargeur…) sont × 0,65, une seule fois par arme, côté serveur. | Sons trop forts, et pareil pour tout le monde |
| WeaponSystem ▸ **GunAnimator** + **GunAnimConfig** | Sons des animations × `C.SoundScale` (0,65) | Sons trop forts |
| StarterPlayerScripts ▸ **CursorFreeUI** | Quand une des 4 fenêtres libère le curseur, le **viseur de l'arme passe sous la fenêtre**. Il repasse au-dessus à la fermeture. | Le joueur voit tout de suite que c'est sa souris qui bouge |

## Réglages

- **Sons d'animation** : `GunAnimConfig` ▸ `C.SoundScale` (1 = volume d'avant, 0,6 = -40 %, 0,7 = -30 %).
- **Son de tir** : `* 0.65` dans les 3 **Stats** (ligne `Sounds = { Fire = … }`).
- **Sons du Handle** : `SCALE = 0.65` en haut des 3 **GunWeld**.

## Tests

1. Tire, recharge, équipe et inspecte chaque nouvelle arme : le son est plus doux.
2. En arène, en lock avec une arme, ouvre le vote de map / server hop / Mk47 / serveur vide : le viseur est derrière la fenêtre et le curseur est devant. Ferme : le viseur revient au-dessus et le lock reprend.
