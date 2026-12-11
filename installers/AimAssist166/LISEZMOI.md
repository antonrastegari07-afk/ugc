# 🎯 v166 — AimAssist166 : retour à l'ancien système de visée, corrigé seulement de loin

Remplace **AimAssist165** et **AimAssist164**. C'est l'**ancien système** (celui d'avant la v164) : le module « façon Fortnite » n'est plus utilisé.

## Installation (dans l'ordre)
1. Retirer la version installée (165 ou 164) :
```lua
require(game.ServerStorage.INSTALLERS_v165.AimAssist165)("uninstall")
```
(ou, si tu as encore la 164 : `require(game.ServerStorage.INSTALLERS_v164.AimAssist164)("uninstall")`)

2. Vérifier :
```lua
require(game.ServerStorage.INSTALLERS_v166.AimAssist166)("check")
```
3. Installer :
```lua
require(game.ServerStorage.INSTALLERS_v166.AimAssist166)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v166.AimAssist166)("uninstall")` (ou Ctrl+Z).
Si la 164 ou la 165 est encore là, le `check` le dit et refuse d'installer : rien n'est modifié.

## Ce qui reste comme avant
**De près, tout est identique à l'ancien système.** Même cercle « ça touche », même suivi mobile, même bonus de près, même ralentissement manette.

## Ce qui change (seulement ce qui n'allait pas)
- **De loin, la zone « ça touche » ne dépasse plus la taille du perso à l'écran.**
  - Avant, le cercle gardait la même taille à 150 studs qu'à 10, alors que le perso devient minuscule.
  - Il y a un **minimum** : la zone ne descend jamais sous 45 % du cercle normal. De très loin, il reste une petite aide.
- **Suivi mobile** :
  - pleine force jusqu'à 60 studs ;
  - puis il baisse jusqu'à 0 à 300 studs (avant : pleine force jusqu'à 600 studs).
- **Tête** : zone 0,52 au lieu de 0,60, donc un peu moins de headshots « offerts ». Aucune aide ne tire vers le torse, donc le headshot reste possible.
- **Lunette du sniper** : la redirection marche comme hors visée, avec le **même cercle à l'écran** (pas agrandi). C'était une demande des joueurs.

## Taille de la zone « ça touche » (écran 1080 px de haut sur PC, 390 sur téléphone)
| Distance | PC avant | PC après | Mobile avant | Mobile après |
|---|---|---|---|---|
| 10 studs | 21 px | 21 px (100 %) | 13 px | 13 px (100 %) |
| 30 studs | 21 px | 21 px (100 %) | 13 px | 13 px (100 %) |
| 60 studs | 21 px | 21 px (100 %) | 13 px | 13 px (100 %) |
| 100 studs | 21 px | 21 px (100 %) | 13 px | 11 px (85 %) |
| 150 studs | 19 px | 14 px (76 %) | 13 px | 7 px (57 %) |
| 200 studs | 16 px | 11 px (68 %) | 12 px | 6 px (51 %) |
| 300 studs | 10 px | 9,5 px (minimum) | 9 px | 6 px (minimum) |

## Réglages (WeaponSystem ▸ WeaponFeelConfig)
- `PCBodyCap` (1,1) et `MobileBodyCap` (1,6) : taille max de loin, par rapport au perso. Plus haut = plus gros de loin.
- `FarMinFrac` (0,45) : le minimum de loin.
- `TrackFullUntil` (60) et `TrackZeroAt` (300) : distances du suivi mobile.
- `HeadRadius` (0,52) : la tête. Remets 0,60 pour revenir exactement à l'ancien réglage.

## Testé
- Syntaxe et désinstallation OK, aucune nouvelle variable globale.
- Installé avec les autres installeurs v164, v165 et v166, dans 40 ordres mélangés : OK.
