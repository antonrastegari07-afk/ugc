# v145 — Fixes145 : lunette propre, cercle fixe, tir exact, marche dans toutes les vues

> ✅ **À installer APRÈS la v144** (ordre : … → v143 → v144 → v145). La v143 et la v144 doivent être installées.

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v145.Fixes145)("check")
require(game.ServerStorage.INSTALLERS_v145.Fixes145)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v145.Fixes145)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.

Un seul script est modifié : **ReplicatedStorage ▸ WeaponSystem ▸ WeaponController**.
Pas de points gagnés ou perdus, aucune boucle permanente, rien de nouveau envoyé au serveur.

## 1. Pendant la lunette : seulement les boutons

Quand la lunette est affichée, **toutes les autres interfaces sont cachées** : shop, quêtes, compteurs, notifs, barre d'inventaire, liste des joueurs, emotes…

Restent affichés :
- les **boutons de contrôle** : tir, visée, recharge, saut, sprint, glissade, vue, shift-lock, joystick ;
- les **retours de tir** : dégâts, direction des coups reçus, headshot, kill.

À la sortie de la lunette, tout revient **exactement comme avant** :
- une fenêtre que le jeu ferme pendant la visée reste fermée ;
- une interface que tu avais cachée avec « Hide Gui » reste cachée ;
- rien n'est détruit.

La liste des interfaces gardées est en haut du bloc `[Fixes145]` (`SCOPE.Keep`), la liste des éléments Roblox cachés dans `SCOPE.HideCore`.

La barre du haut de Roblox (menu, chat, micro) ne peut pas être cachée de façon fiable : elle reste.

## 2. Le cercle ne bouge plus et il est centré

La v143 avait un effet « ombre du tube » : le cercle se décalait quand la caméra bougeait. En visée épaule, la caméra bouge un peu tout le temps, donc le cercle n'était jamais bien centré.

C'est **supprimé**. L'ouverture animée du cercle est supprimée aussi. Le cercle est **fixe**, à sa taille finale, toujours centré sur la croix.

## 3. La balle part exactement sur la croix

Dans la lunette (armes à 1 balle) :
- **pas d'aide à la visée** qui dévie la balle vers un ennemi proche ;
- **pas de dispersion**, même en bougeant.

La balle part pile au centre de la croix. Hors lunette, rien ne change.

Comme avant, si un mur est entre ton arme et la cible, la balle s'arrête sur le mur.

## 4. La lunette marche dans toutes les vues, sans voir son perso

| Vue | Ce qui se passe |
|---|---|
| **1re personne** | Comme avant : la caméra est déjà à l'œil. |
| **3e personne lock** (visée épaule) | La caméra passe **à l'œil** pendant la lunette. Ton perso et ton arme sont cachés chez toi seulement (les autres te voient normalement). Retour à l'épaule dès que tu arrêtes de viser. |
| **3e personne libre** (PC) | Clic droit (ou Q / manette) avec une arme à lunette : la caméra passe en 1re personne le temps de viser, puis revient **au même zoom qu'avant**. Avant, viser ne faisait rien dans cette vue. |

Sur mobile, il n'y a que 2 vues (1re personne et lock) : les deux marchent, avec « maintenir = viser, relâcher = tir » et le doigt qui peut glisser pour tourner la vue.

## Modifs

| Modif | Rôle |
|---|---|
| P1 / P2 | Cercle fixe : plus d'ombre de tube ni d'ouverture animée. |
| P3 | Lunette au-dessus de l'anneau d'aide, sous les boutons. |
| P4 / P5 | Seulement les boutons pendant la lunette, tout est remis après. |
| P6 | Visée épaule : caméra à l'œil, perso caché. |
| P7 / P8 | Tir exact sur la croix dans la lunette. |
| P9 / P10 | Nettoyage à la mort et quand on range l'arme. |
| P11 / P12 / P13 | PC, 3e personne libre : passage en 1re personne le temps de viser. |

## À tester

1. Mobile, 1re personne : maintenir le bouton de visée → lunette, seulement les boutons → glisser → relâcher → tir sur la croix, l'interface revient.
2. Mobile, mode lock : pareil, sans voir son perso dans la lunette.
3. PC, mode lock et 1re personne : clic droit.
4. PC, 3e personne libre (dézoomé) : clic droit → lunette ; relâcher → retour au même zoom.
