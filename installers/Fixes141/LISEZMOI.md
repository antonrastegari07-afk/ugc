# v141 — Fixes141 : en arrivant en PvP, ta dernière arme est déjà en main

> ✅ **À installer APRÈS la v140** (ordre : … → v139 → v140 → v141).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v141.Fixes141)("check")
require(game.ServerStorage.INSTALLERS_v141.Fixes141)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v141.Fixes141)("uninstall")` (ou Ctrl+Z). Tout revient comme en v140.
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.

Ce changement est 100 % côté client :
- pas de points gagnés ou perdus ;
- rien d'envoyé au serveur ;
- on équipe seulement une arme que le joueur a déjà.

## Ce qui change

**Quand tu arrives en PvP par le TP**, une arme est mise en main tout de suite :
1. ta **dernière arme** tenue en PvP (arme à feu ou faux) ;
2. si tu ne l'as pas, la **1re arme de ton inventaire**, dans l'ordre de la hotbar.

- La dernière arme est retenue même si tu **changes de serveur** pour aller en PvP.
- Rien ne se passe si tu as déjà une arme en main.
- **Au respawn en PvP**, la même règle s'applique. Tu reprends l'arme tenue en mourant. Si tu n'avais rien en main, c'est ta dernière arme, sinon la 1re de l'inventaire.
- **Si le serveur redonne les armes juste après ton arrivée** (armes de streak, VIP), il recrée les armes et celle en main disparaissait. Maintenant, la même arme est remise en main : 2 fois au maximum, pendant 8 s, et seulement si tu n'as rien pris toi-même.

## Performance

- Aucune boucle : le script réagit seulement à l'entrée en PvP, à l'arrivée des armes dans le sac et au respawn.
- Toutes les surveillances s'arrêtent seules après quelques secondes.

| Script | Modif |
|---|---|
| StarterPlayerScripts ▸ **PvPRespawnHelper** | E1, E2 : mémoire de la dernière arme. E3, E4 : choix de l'arme, et rééquipement si le serveur recrée les armes. E5 : on retient la dernière arme tenue en PvP. E6 : règle du respawn. E7 : mise en main à l'arrivée en PvP. |

Pour couper seulement la mise en main à l'arrivée : dans **PvPRespawnHelper**, mets `ENTRY_EQUIP = false`.
