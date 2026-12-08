# v150 — Fixes150 : en visée lock, la lunette vise exactement là où était le curseur

> ✅ **À installer APRÈS la v149** (ordre : … → v148 → v149 → v150).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v150.Fixes150)("check")
require(game.ServerStorage.INSTALLERS_v150.Fixes150)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v150.Fixes150)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.

Un seul script est modifié : **ReplicatedStorage ▸ WeaponSystem ▸ WeaponController**.

## Le problème (mode lock seulement)

En mode lock, le curseur vise le long de la ligne de la **caméra épaule** (derrière et à côté du perso). En entrant dans la lunette, la caméra se déplaçait :
- les versions précédentes la mettaient à **l'œil** du perso ;
- avec les autres armes, la visée épaule la **rapproche** de l'épaule.

Une caméra qui change de place regarde parallèlement à l'ancienne ligne, mais pas sur la même ligne. Selon la distance de la cible, la croix ne tombait donc pas pile là où était le curseur. En 1re personne, la caméra ne bouge pas, c'est pour ça que c'était parfait.

## La correction

Avec une arme à lunette en mode lock, **la caméra ne bouge plus du tout** en visant : pas de rapprochement, pas de passage à l'œil. **Seul le zoom change.**

- **Croix :** même rayon que le curseur juste avant de viser, au pixel près, à toutes les distances.
- **Tir :** il part sur ce même rayon, comme avant.
- **Perso :** il est toujours caché chez toi pendant la lunette, donc il ne gêne jamais la vue. Les autres te voient normalement.
- **Transition :** aucun saut de vue à l'entrée ni à la sortie, puisque la caméra ne change pas de place.

Les autres armes (sans lunette) gardent la visée épaule habituelle.
