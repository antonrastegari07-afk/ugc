# ⚡ v187 — Lag187 : plus de mini-pic toutes les 6 s dans le shop UGC, fenêtres d'event construites seulement si l'event est pour le joueur

## Installation (dans Studio, sur une COPIE d'abord)
```lua
require(game.ServerStorage.INSTALLERS_v187.Lag187)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v187.Lag187)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v187.Lag187)("uninstall")` (ou Ctrl+Z).
⚠️ Installe-le APRÈS la v186 (il modifie aussi UGC SHOP GENERATOR, dans une autre fonction).

## 🔍 Ce que la sonde après v186 a montré
- **UGCshop +119 toutes les ~6,5 s** : le serveur (stock restant) renvoie l'état des stocks à tout le monde
  toutes les ~6 s. Pour chaque item, le shop détruisait puis recréait son dégradé (UIGradient + son tween),
  même quand rien n'avait changé. 119 objets neufs à chaque envoi, pour tous les joueurs, tout le temps.
- **HalloweenEventUI (669 éléments)** : l'event d'Halloween est fini (10 novembre) et désactivé, mais sa
  fenêtre était quand même construite chez chaque joueur à l'arrivée, puis jamais montrée.

## ⚡ Ce qui change
- **UGC SHOP GENERATOR** : le dégradé d'une carte n'est recréé que si la carte change d'état
  (en stock ↔ épuisé) ou s'il n'existe pas. Même rendu qu'avant.
- **HalloweenEvent_Client et ChristmasEvent_Client** : avant de construire la fenêtre, le script fait la même
  vérification que le serveur (event activé ou testeur, date de fin + ShowAfterEndDays). Si l'event n'est pas
  pour ce joueur, rien n'est construit et les prompts de l'event sont désactivés, comme avant.
  - Halloween : plus aucune fenêtre construite (event fini).
  - Noël : **rien ne change maintenant** (event en cours). Après la fin, la fenêtre ne sera plus construite.
  - Marge de 2 jours sur la date (horloge du téléphone décalée) : en cas de doute, l'ancien comportement reste.

## 🔎 Pics CPU / GPU : ce que j'ai vérifié
- **Boucles à chaque image (client)** : toutes limitées ou légères. Rien de lourd en continu.
- **Scans complets du Workspace** : seulement au démarrage, jamais en boucle.
- **Serveur** : les boucles rapides attendent toutes une fin de chargement ou d'achat, avec une limite de temps.
- **GPU** : éclairage en ShadowMap, ombres globales coupées → les 40 lumières « Shadows » ne coûtent rien de plus.
  Le plus gros poste, ce sont les **particules : ~340 émetteurs actifs, ~6 100 particules/s au total**.
  - « achat presenter + effects / effects / Heal Part » : 156 émetteurs, ~2 700/s
  - « effects / Heal Part » : ~1 500/s
  - « DonationEffect2 » : ~730/s
  Roblox baisse déjà les particules sur les appareils faibles, mais c'est la piste si des joueurs mobiles
  lâchent près du spawn. Je n'y ai pas touché (c'est ton décor).
- **Halloween encore actif** : les scripts HalloweenGhosts et BAT FLY animation tournent encore
  (fantômes et chauves-souris animés). Coût faible, mais c'est du décor d'Halloween en décembre.

## 🔬 Mesure
Garde la sonde JoinLagProbe185, rejoue en Studio et envoie-moi la console (F9).
On devrait voir : plus de « UGCshop +119 » toutes les 6 s, et plus de HalloweenEventUI.
