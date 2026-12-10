# 🎯 v152 — Aide à la visée mobile un peu plus forte de près

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v152.AimClose152)("check")
require(game.ServerStorage.INSTALLERS_v152.AimClose152)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v152.AimClose152)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.
Les 14 installeurs v152 marchent ensemble **dans n'importe quel ordre** (testé : installer / retirer chacun sans casser les autres).

**Scripts modifiés :**
- **ReplicatedStorage ▸ WeaponSystem ▸ WeaponFeelConfig** : 3 réglages ajoutés (`CloseBoost = 0.25`, `CloseNear = 8`, `CloseFar = 25`).
- **ReplicatedStorage ▸ WeaponSystem ▸ WeaponController** : calcul de l'aimant.

**Pourquoi.** De près, le corps est énorme à l'écran. Le petit cercle d'aide était mesuré depuis le **centre** des pièces, donc il n'attrapait presque plus rien : l'aide devenait inutile.

**Ce qui change (mobile seulement) :**
- De près, la distance est mesurée depuis le **bord** de la pièce.
- La force et le rayon montent doucement jusqu'à **+25 %** à 8 studs ou moins.
- Au-delà de 25 studs, rien ne change (de loin, c'est exactement comme avant).
- Le `SnapRadius` du tir automatique reste à **0.70**. PC et console ne sont pas touchés.

**Régler :** `CloseBoost = 0` dans WeaponFeelConfig coupe complètement ce bonus.
