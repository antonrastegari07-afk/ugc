# 💚 v164 — KillHeal164 : +75 PV après un kill en arène

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v164.KillHeal164)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v164.KillHeal164)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v164.KillHeal164)("uninstall")` (ou Ctrl+Z).

**Modifié :** ServerScriptService ▸ CombatSystem ▸ CombatServer (1 bloc).
**Créé :** StarterPlayerScripts ▸ **KillHealFX** (LocalScript).

## Ce qui change
- Après un kill en arène, le **serveur** rend **+75 PV** au tueur, sans dépasser sa vie max, et seulement s'il est encore en vie.
  - C'est le même kill que celui qui compte pour le classement : le client ne peut pas le provoquer.
- **Effet** : un contour **vert discret** sur les bords de l'écran pendant environ 0,7 s.
- **Son** : mets un Sound nommé **KillHeal** dans **SoundService**. Il sera joué à chaque soin. Sans ce son, il n'y a rien et aucune erreur.
- Aucune boucle : tout part du message du serveur.

## Testé
- Syntaxe et désinstallation OK.
- Les autres écouteurs de CombatEvent (ArenaHUD, CombatHUD, DeathCam) ignorent ce nouveau message : vérifié dans leur code.
- Aucun anti-triche du serveur ne surveille la vie qui remonte : vérifié.
