# 💪 v152 — Bras gauche des nouvelles armes en 3e personne

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v152.ArmFix152)("check")
require(game.ServerStorage.INSTALLERS_v152.ArmFix152)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v152.ArmFix152)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.
Les 14 installeurs v152 marchent ensemble **dans n'importe quel ordre** (testé : installer / retirer chacun sans casser les autres).

**Script modifié :** **ReplicatedStorage ▸ WeaponSystem ▸ WeaponController** (1 changement).

**Cause.** Chaque tir jouait l'ancienne animation « Recoil » du vieux kit d'armes. Elle prenait les épaules du perso, ce qui faisait partir le bras gauche. Les animations du joueur sont envoyées aux autres, donc **tout le monde** voyait le bug.

**Correction.** Cette animation n'est plus chargée pour les nouvelles armes animées (attribut `GunAnimSet` / `GunAnimOn`). Les anciennes armes gardent leur recul comme avant. Les animations d'équipement des anciennes armes ne sont pas réactivées.
