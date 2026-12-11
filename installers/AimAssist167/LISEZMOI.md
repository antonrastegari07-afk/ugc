# 🎯 v167 — AimAssist167 : l'ancien système de visée, un peu plus large, jamais plus fort qu'avant

## Installation
Si **AimAssist166** est installé, retire-le d'abord (l'installeur refuse sinon, rien n'est modifié) :
```lua
require(game.ServerStorage.INSTALLERS_v166.AimAssist166)("uninstall")
```
Ensuite :
```lua
require(game.ServerStorage.INSTALLERS_v167.AimAssist167)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v167.AimAssist167)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v167.AimAssist167)("uninstall")` (ou Ctrl+Z).

**Modifiés :** ReplicatedStorage ▸ WeaponSystem ▸ **WeaponController** (6 changements) et **WeaponFeelConfig** (réglages).

## Ce qui change par rapport à la v166
- **De près (jusqu'à 100 studs) : exactement l'ancien système** (100 %), sur PC comme sur mobile.
- **De loin**, le cercle de redirection du tir est **un peu plus grand** qu'en v166 et il agit **un peu plus loin**.
  Mais il ne dépasse **jamais** l'ancien système (celui qui était trop « cheaté » de loin).
- Le suivi (tracking) mobile baisse doucement avec la distance : 100 % jusqu'à 80 studs, puis 0 à 400 studs.
- La tête reste un peu plus petite (`HeadRadius 0.52`) : le headshot reste possible et équilibré.
- La lunette (sniper) utilise le même calcul que le reste.

## Taille du cercle (en pixels)
| Distance | PC avant | PC v166 | **PC v167** | Mobile avant | Mobile v166 | **Mobile v167** |
|---|---|---|---|---|---|---|
| 10 à 100 studs | 21,2 | 21,2 | **21,2** (100 %) | 13,1 | 11,1 à 100 m | **13,1** (100 %) |
| 150 studs | 18,6 | 14,1 | **16,7** (90 %) | 13,1 | 7,4 | **9,3** (71 %) |
| 200 studs | 15,5 | 10,6 | **12,5** (81 %) | 11,6 | 5,9 | **7,2** (62 %) |
| 300 studs | 9,9 | — | **9,9** | 8,8 | — | **7,2** (82 %) |
| 400 studs | 5,0 | — | **5,0** | 6,1 | — | **6,1** |

## Régler (WeaponFeelConfig)
- `PCBodyCap` (1.3) / `MobileBodyCap` (2.0) : plus grand = cercle plus grand de loin.
- `FarMinFrac` (0.55) : taille minimale de loin, en part du cercle normal.
- `TrackFullUntil` (80) / `TrackZeroAt` (400) : distances du suivi mobile.

## Testé
Syntaxe OK, aucune nouvelle variable globale, 40 ordres d'installation mélangés OK avec les autres installeurs.
