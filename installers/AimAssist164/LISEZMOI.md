# 🎯 v164 — AimAssist164 : aide de visée façon Fortnite (mobile + manette), PC plus juste de loin

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v164.AimAssist164)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v164.AimAssist164)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v164.AimAssist164)("uninstall")` (ou Ctrl+Z).

**Modifiés :** WeaponSystem ▸ WeaponController (9 retouches), WeaponSystem ▸ WeaponFeelConfig (1).
**Créé :** WeaponSystem ▸ **AimAssistFN** (ModuleScript).

## Ce qui change
- **📱🎮 Mobile et manette** : nouvelle aide inspirée de Fortnite, qui passe uniquement par la caméra (la balle n'est jamais déviée par ce module).
  - **Ralentissement** : le viseur ralentit sur un ennemi (35 % sur mobile, 45 % en visée).
  - **Suivi** : si l'ennemi bouge, la caméra le suit en partie (environ 55 %).
  - **Aimant léger** : il agit seulement quand tu bouges ou tournes la vue, et vise toujours le **torse**, jamais la tête.
  - **Aimant de visée** : quand tu commences à viser près d'un ennemi, la vue glisse vers son torse en 0,15 s (environ 60 % de l'écart). Une fois par visée, avec 0,5 s d'attente : impossible à spammer.
  - **Tout est mesuré en angle**, donc l'aide est **identique dans la lunette du sniper** (avant, elle y était plus faible).
  - Plus d'aide au-delà de 220 studs, ni à travers un mur, ni sur un coéquipier ou un mort.
- **🖱️ PC** : la souris garde le cercle où le tir touche automatiquement.
  - **De loin**, ce cercle ne dépasse plus la taille du perso à l'écran (environ 20 à 25 % plus petit vers 300 studs).
  - **De près**, rien ne change.
- **🔭 Lunette** : la redirection du tir marche comme hors visée (avant, elle était coupée dans la lunette).
- **🎯 Headshots** : la zone « tête » de l'aide est **30 % plus petite** (0,60 → 0,42), donc moins de headshots « offerts ».
- **📱 Tir auto** : il reste comme avant de près ; de loin, il faut être un peu plus près du corps (au plus −25 % au-delà de 300 studs).
- **Option** : le réglage « Aim Assist » coupe toujours tout.

## Testé
- Simulation avec le vrai Luau (`test/run.py installers/AimAssist164/AimAssistFN.new.lua`) : **14 sur 14**.
  - Ce qui est vérifié : pas d'aimbot quand on ne touche à rien, ralentissement, suivi, aimant de visée et anti-spam, mur, téléportation, torse et pas la tête, coéquipier, mort, au-delà de 220 studs.
- Syntaxe et désinstallation OK, aucune variable inconnue.
- Installé avec les 8 autres installeurs v164, dans 40 ordres mélangés : OK.
