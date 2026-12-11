# ⏳ v166 — SubPrice166 : prix « jamais perdant » des abonnements x5 / x10 + ProductCatalog

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v166.SubPrice166)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v166.SubPrice166)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v166.SubPrice166)("uninstall")` (ou Ctrl+Z).

**⚠️ Change aussi les prix sur le Creator Hub** (Monetization ▸ Developer Products). C'est Roblox qui décide du prix payé, pas le jeu :

| Produit | ID | Prix actuel | Nouveau prix |
|---|---|---|---|
| Abonnement x5 (30 jours) | 3738659058 | 1199 | **1999** |
| Abonnement x10 (30 jours) | 3738659296 | 2399 | **3999** |
| Gift abonnement x5 | 3738803826 | 1199 | **1999** |
| Gift abonnement x10 | 3738803524 | 2399 | **3999** |

**Modifiés :**
- **ProductCatalog** : les 4 produits sont ajoutés, avec une nouvelle catégorie « ⏳ Abonnements 30 j » (les cadeaux vont dans « Cadeaux ») ;
- **GIFT_CONFIG** : prix des 2 cadeaux ;
- **SubscriptionPopup** : prix de secours, seulement si Roblox ne répond pas.

Le serveur compare toutes les 6 h le catalogue aux vrais prix Roblox. Tant que le Creator Hub n'est pas changé, il l'écrit dans la console (⚠️ [EconStats]).

## Le calcul
**Ce que coûte un joueur abonné** (lu dans le script de points `time.lua`) :
- Les points passifs : 1 point par seconde × le multiplicateur. Les multiplicateurs **s'additionnent**.
- L'abonnement x10 ajoute au plus **10 points par seconde**, et le x5 au plus **5**. Le bonus groupe et Premium (+0,1 / +0,1) s'ajoute à côté et ne grossit pas l'abonnement. Les checkpoints et les kills ne sont pas multipliés.
- **Pire cas** : le joueur farme **24 h sur 24 pendant 30 jours** (c'est possible avec le reload AFK). Ça fait 2 592 000 secondes.
  - x10 : 25 920 000 points en plus ;
  - x5 : 12 960 000 points en plus.
- **Ce que te coûtent ces points en UGC** :
  - UGC normal : 2 000 000 points pour 100 R$ ;
  - UGC [EMISSIVE] : 6 000 000 points pour 500 R$, le pire cas.

| | Pire cas (tout en EMISSIVE) | Tout en UGC normaux |
|---|---|---|
| x10 / 30 jours | 4,3 UGC → **2 160 R* | 13 UGC → 1 296 R$ |
| x5 / 30 jours | 2,2 UGC → **1 080 R* | 6,5 UGC → 648 R$ |

**Ce que tu touches :**
- tu reçois 70 % du prix (Roblox garde 30 %) ;
- avec **Roblox Plus**, le joueur paie environ 20 % de moins (ton jeu affiche déjà « 1280 au lieu de 1599 »). Dans le pire cas, tu touches donc **56 %** du prix.

| | Prix | Tu touches (normal) | Tu touches (Roblox Plus) | Pire coût | Bilan dans le pire des pires cas |
|---|---|---|---|---|---|
| x5 actuel | 1199 | 839 | 671 | 1 080 | **−241 à −409 R* ❌ |
| x10 actuel | 2399 | 1 679 | 1 343 | 2 160 | **−481 à −817 R* ❌ |
| **x5 nouveau** | **1999** | 1 399 | 1 119 | 1 080 | **+39 à +319 R* ✅ |
| **x10 nouveau** | **3999** | 2 799 | 2 239 | 2 160 | **+79 à +639 R* ✅ |

**Seuils exacts « jamais perdant »** :
- avec la réduction Roblox Plus : x5 ≥ 1 929 R$, x10 ≥ 3 858 R$ ;
- sans Roblox Plus : x5 ≥ 1 543 R$, x10 ≥ 3 086 R$. Ce sont presque les anciens prix 1599 / 3199.

**En vrai, tu gagnes beaucoup plus** : presque personne ne farme 24 h sur 24 pendant 30 jours, et les UGC EMISSIVE ont un stock limité.
- Un abonné qui joue 6 h par jour ne coûte que 1/4 du pire cas.
- Exemple : un x10 à 6 h par jour coûte au plus 540 R$, alors que tu touches au moins 2 239 R$.

Racheter plusieurs mois d'un coup ou cumuler x5 et x10, c'est payé à chaque fois : chaque achat couvre ses propres 30 jours.

## ⚠️ À savoir (pas modifié ici)
Les **pass permanents** finissent par coûter plus qu'ils ne rapportent, dans le pire cas (24 h sur 24, tout en EMISSIVE) :

| Pass | Tu touches | Pire coût par mois | Moment où ça devient perdant |
|---|---|---|---|
| x10 permanent (7999) | 5 599 | 2 160 R$ | après environ 2,6 mois |
| x5 permanent (3999) | 2 799 | 1 080 R$ | après environ 2,6 mois |
| x2 permanent et VIP (499 chacun, +2 points par seconde) | 349 | 432 R$ | en moins d'un mois |

## Testé
- Le ProductCatalog modifié se charge avec le vrai Luau : les 4 produits ont le bon nom, le bon prix et la bonne catégorie (51 prix de produits au total).
- Syntaxe et désinstallation OK, aucune nouvelle variable globale.
- Les 40 ordres mélangés avec les autres installeurs sont OK.
