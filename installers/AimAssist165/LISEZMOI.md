# 🎯 v165 — AimAssist165 : visée équilibrée (headshots possibles, hitbox plus petites, moins fort de loin)

Remplace **AimAssist164**.

## Installation (dans l'ordre)
1. Retirer l'ancienne version :
```lua
require(game.ServerStorage.INSTALLERS_v164.AimAssist164)("uninstall")
```
2. Vérifier :
```lua
require(game.ServerStorage.INSTALLERS_v165.AimAssist165)("check")
```
3. Installer :
```lua
require(game.ServerStorage.INSTALLERS_v165.AimAssist165)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v165.AimAssist165)("uninstall")` (ou Ctrl+Z).

Si AimAssist164 est encore là, le `check` le dit et refuse d'installer : rien n'est modifié.

## Les problèmes de la v164
- **Headshot impossible (mobile / manette)** : l'aide tirait **toujours** le viseur vers le torse, même quand il était déjà sur la tête. Ça touchait l'aimant léger et l'aimant de visée.
- **Hitbox beaucoup plus grosses** : le cercle « ça touche » grandissait **en visée** (environ ×1,3) et **dans la lunette du sniper** (environ ×3,6).
  - Un tir un peu à côté était donc redirigé sur le corps, de près comme de loin, aussi sur PC.
  - Un tir un peu à côté de la tête partait sur le torse.
- **Suivi trop fort de loin.**

## Ce qui change
- **Tête protégée (mobile / manette)** : si ton viseur est **sur la tête**, l'aide ne le tire plus vers le torse.
  - Le suivi garde ta visée sur la tête quand l'ennemi bouge, environ 45 % de son mouvement, sans coller.
  - Le headshot reste à faire **toi-même** : l'aide ne va jamais **vers** la tête.
- **Zone de tête équilibrée** : 0,52. C'était 0,60 avant la v164 (trop facile) et 0,42 en v164 (trop dur).
- **Cercle de la même taille à l'écran** en visée et dans la lunette (plus d'agrandissement). La lunette garde l'aide, avec le même cercle qu'hors visée.
- **Le cercle ne dépasse jamais le corps à l'écran** :
  - PC : au plus la demi-taille du perso ;
  - mobile : un peu plus large (×1,3), car le doigt est moins précis.
  - De loin, il rétrécit avec le perso. De près, rien ne change.
- **Plus c'est loin, moins c'est fort (suivi, ralentissement, aimant)** :
  - pleine force jusqu'à **20 studs** ;
  - puis baisse rapide : environ **25 % à 85 studs**, presque rien à 140 ;
  - **plus rien au-delà de 150 studs** (avant : 220).
- **Inchangé** :
  - le PC n'a pas d'aide sur la caméra ;
  - l'option « Aim Assist » coupe tout ;
  - le tir auto mobile est un peu plus exigeant de loin.

## Réglages (si tu veux ajuster)
- WeaponSystem ▸ **WeaponFeelConfig** :
  - `HeadRadius` (tête) ;
  - `PCBodyCap` (cercle sur PC) ;
  - `MobileBodyCap` (cercle sur mobile).
- WeaponSystem ▸ **AimAssistFN** :
  - `FullUntil` et `ZeroAt` (distances) ;
  - `FalloffCurve` (vitesse de la baisse) ;
  - `HeadMargin` (marge autour de la tête).

## Testé
- Simulation avec le vrai Luau (`test/run.py installers/AimAssist165/AimAssistFN.new.lua`) : **18 sur 18**.
  - Ce qui est vérifié :
    - viseur sur la tête : il reste sur la tête, en marchant et en visant ;
    - juste au-dessus de la tête : retour vers le torse ;
    - suivi fort à 20 studs, faible à 85, presque nul à 140, rien à 160 ;
    - pas d'aimbot quand on ne touche à rien ;
    - mur, mort, coéquipier, téléportation, anti-spam de l'aimant de visée.
- Syntaxe et désinstallation OK, aucune nouvelle variable globale.
- Installé avec les 8 autres installeurs v164 et MapVoteFix165, dans 40 ordres mélangés : OK.
