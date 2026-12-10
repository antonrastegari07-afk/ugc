# 💥 v152 — Effet de kill instantané sur le curseur (seulement si sûr)

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v152.KillFast152)("check")
require(game.ServerStorage.INSTALLERS_v152.KillFast152)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v152.KillFast152)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.
Les 14 installeurs v152 marchent ensemble **dans n'importe quel ordre** (testé : installer / retirer chacun sans casser les autres).

**Scripts modifiés :**
- **ReplicatedStorage ▸ WeaponSystem ▸ WeaponController** (2 changements) ;
- **ReplicatedStorage ▸ WeaponSystem ▸ WeaponServer** (1 changement : le message « Killed » dit aussi **qui** est mort).

**Comment ça marche.** L'effet de kill se joue tout de suite chez le tireur, **seulement si c'est sûr** :
- le tir fait plus de dégâts que la vie restante, avec 1 point de marge ;
- la cible n'a ni bouclier d'apparition ni ForceField ;
- la cible n'a pas déjà eu un effet prédit dans les 3 dernières secondes.

Quand le serveur confirme ce kill, l'effet n'est **pas rejoué**. Si la prédiction était fausse, le vrai kill de cette cible joue l'effet normalement : aucun kill n'est avalé.

C'est **seulement visuel**. Les points et les kills sont toujours décidés par le serveur.
