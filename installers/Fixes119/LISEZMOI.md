# v119 — Fixes119

À installer **par-dessus la v118** déjà installée (Fixes118 + ChatTips118).

```lua
require(game.ServerStorage.INSTALLERS_v119.Fixes119)("check")
require(game.ServerStorage.INSTALLERS_v119.Fixes119)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v119.Fixes119)("uninstall")` (ou Ctrl+Z).

**Modifie :** StarterPlayer ▸ StarterPlayerScripts ▸ **KillTopShowcase** (3 petites lignes).
- Le contour noir du Mk47 (`Highlight`) s'allume seulement quand tu es près (moins de 160 studs), comme les particules.
- Avant, il restait allumé même de loin. C'est l'effet le plus coûteux pour la carte graphique, surtout sur mobile.

Rien d'autre ne change.
