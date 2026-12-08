# v148 — Fixes148 : visée lock à la lunette sans saut, perso jamais visible, pas de visée en 3e personne libre

> ✅ **À installer APRÈS la v147** (ordre : … → v146 → v147 → v148).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v148.Fixes148)("check")
require(game.ServerStorage.INSTALLERS_v148.Fixes148)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v148.Fixes148)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.

Un seul script est modifié : **ReplicatedStorage ▸ WeaponSystem ▸ WeaponController**.

## 1. En visée lock, la vue partait vers le haut

**Cause :** la caméra épaule (mode lock) regarde un peu **vers le bas** : elle est placée au-dessus et derrière le perso. Dans la lunette, la v145 reprenait l'angle « brut » de la visée, sans cette plongée. Résultat : l'image sautait vers le haut, et comme le tir suit la caméra, il partait plus haut aussi.

**Correction :** dans la lunette, la caméra garde **exactement la direction de la vue épaule**. Seule sa position change : elle passe à l'œil. Ce que tu visais reste sous la croix quand tu entres dans la lunette.

## 2. Son perso visible dans la lunette (à la sortie)

**Cause :** quand tu arrêtais de viser, la caméra revenait tout de suite à l'épaule, alors que la lunette mettait encore un instant à disparaître. On voyait donc son perso et son pseudo dans le cercle.

**Correction :** la caméra reste à l'œil, perso caché, **jusqu'à ce que la lunette ait complètement disparu**. Elle revient ensuite à l'épaule.

## 3. Pas de visée en 3e personne libre

Comme avant la v145 : on vise seulement en **1re personne** ou en **visée épaule (lock)**. En 3e personne libre, viser ne fait rien, pour le sniper comme pour toutes les armes. Le passage automatique en 1re personne ajouté par la v145 est désactivé.
