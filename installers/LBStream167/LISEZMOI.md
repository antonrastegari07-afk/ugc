# 📉 v167 — LBStream167 : la grosse cause des pics de lag sur téléphone (classements)

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v167.LBStream167)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v167.LBStream167)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v167.LBStream167)("uninstall")` (ou Ctrl+Z).

**Modifiés :** ReplicatedStorage ▸ **LeaderboardCore** et StarterPlayerScripts ▸ **UGCLiveFeedClient**.

## Le problème (pourquoi ça lague par « vagues » sur téléphone)
Ton jeu utilise le **streaming** : la map se charge autour du joueur, et ce qui est loin est retiré.
Les tableaux de classement (Points, Kills, Rebirth, Streak, Dons, UGC live) sont **recopiés dans l'écran du joueur** pour être cliquables.

Avant, à chaque fois que la pièce d'un tableau sortait du streaming (le joueur s'éloigne), sa copie était **détruite**.
Quand le joueur revenait, tout était **reconstruit** :
- jusqu'à **100 lignes × ~40 éléments ≈ 4 000 éléments par tableau**, créés **d'un coup** ;
- plus environ 700 petites animations d'apparition ;
- avec plusieurs tableaux côte à côte, ça fait **des dizaines de milliers d'éléments** en une seule image.

Même chose à **chaque changement de map PvP** (le tableau des kills de la map).

- Sur PC, ça passe en quelques millisecondes.
- Sur téléphone, c'est un **gros pic CPU**, puis tout redevient calme : exactement ce que tu vois.
- Les téléphones ont aussi moins de mémoire, donc le streaming retire et recharge les zones **plus souvent** : il y a encore plus de pics.

En plus, les animations des tableaux (reflets dorés, halo, étincelles) tournaient **à chaque image**, même pour les tableaux retirés ou loin.

## La correction
- La pièce sort du streaming : la copie du tableau est **rangée** (éteinte, détachée) au lieu d'être détruite.
- Elle revient (même nom, même après un changement de map) : la **même copie** est rebranchée, avec les données à jour.
  Il n'y a **plus aucune reconstruction**.
- Si un tableau n'est pas revenu au bout de **10 minutes**, il est libéré, pour ne pas garder de mémoire pour rien.
- Les animations d'un écran éteint (tableau rangé, menu caché) **ne calculent plus rien**.
- Sinon, rien ne change : même affichage, mêmes boutons (Donate, ALL / FRIENDS / FIND ME), mêmes mises à jour.

## Testé
- Simulation avec le vrai Luau (`python3 installers/LBStream167/test/run.py`), avec le code exact de l'installeur :
  - rangé quand la pièce sort ;
  - **0 reconstruction** au retour, et aussi en cas de retour très rapide ou de changement de map ;
  - les réglages de la nouvelle SurfaceGui sont recopiés ;
  - libéré après 10 min ;
  - une copie détruite ailleurs est reconstruite normalement.
  - 15/15 OK.
- Syntaxe OK, aucune nouvelle variable globale, 40 ordres d'installation mélangés OK avec les autres installeurs.
