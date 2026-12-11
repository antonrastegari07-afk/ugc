# ⏳ v167 — SubPrice167 : prix « jamais perdant » des abonnements x5 / x10 (sans Roblox Plus)

## Installation
Si **SubPrice166** est installé, retire-le d'abord (l'installeur refuse sinon, rien n'est modifié) :
```lua
require(game.ServerStorage.INSTALLERS_v166.SubPrice166)("uninstall")
```
Ensuite :
```lua
require(game.ServerStorage.INSTALLERS_v167.SubPrice167)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v167.SubPrice167)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v167.SubPrice167)("uninstall")` (ou Ctrl+Z).

**⚠️ Change aussi les prix sur le Creator Hub** (Monetization ▸ Developer Products). C'est Roblox qui fixe le prix payé :

| Produit | ID | Prix actuel | Nouveau prix |
|---|---|---|---|
| Abonnement x5 (30 jours) | 3738659058 | 1199 | **1599** |
| Abonnement x10 (30 jours) | 3738659296 | 2399 | **3199** |
| Gift abonnement x5 | 3738803826 | 1199 | **1599** |
| Gift abonnement x10 | 3738803524 | 2399 | **3199** |

**Modifiés :** **ProductCatalog** (les 4 produits + catégorie « ⏳ Abonnements 30 j »), **GIFT_CONFIG** (prix des cadeaux), **SubscriptionPopup** (prix de secours si Roblox ne répond pas).

## Tu avais raison : je ne double pas les prix
En v166, j'avais compté la réduction **Roblox Plus** comme si c'était toi qui la payais. Tu m'as dit que c'est Roblox qui la paie. Sans elle, le calcul donne :
- **+33 %** (1199 → 1599 et 2399 → 3199), pas le double ;
- les prix actuels 1199 / 2399 ne sont perdants que dans un cas **extrême** : le joueur farme **plus de ~18,6 h par jour pendant 30 jours** ET dépense **tout** en UGC EMISSIVE.
  Avec seulement des UGC normaux, 1199 / 2399 sont déjà sûrs.

## Le calcul
- Pire cas : 24 h sur 24 pendant 30 jours = 2 592 000 secondes.
- L'abonnement ajoute au plus 10 points par seconde (x10) ou 5 (x5) : les multiplicateurs **s'additionnent** dans `time.lua`.
  - x10 : 25,92 M points ;
  - x5 : 12,96 M points.
- Coût en UGC :
  - normal : 2 M points = 100 R$ ;
  - EMISSIVE : 6 M points = 500 R$.

| | Pire coût (tout EMISSIVE) | Tout en UGC normaux |
|---|---|---|
| x10 / 30 jours | 2 160 R$ | 1 296 R$ |
| x5 / 30 jours | 1 080 R$ | 648 R$ |

Tu touches **70 %** du prix :

| | Prix | Tu touches | Pire coût | Bilan dans le pire des cas |
|---|---|---|---|---|
| x5 actuel | 1199 | 839 | 1 080 | −241 R$ ❌ (seulement en cas extrême) |
| x10 actuel | 2399 | 1 679 | 2 160 | −481 R$ ❌ (seulement en cas extrême) |
| **x5 nouveau** | **1599** | 1 119 | 1 080 | **+39 R$** ✅ |
| **x10 nouveau** | **3199** | 2 239 | 2 160 | **+79 R$** ✅ |

Seuils exacts « jamais perdant » : x5 ≥ **1 543 R$**, x10 ≥ **3 086 R$**.

En vrai, tu gagnes bien plus : un abonné qui joue 6 h par jour ne coûte que 1/4 du pire cas.

## Testé
ProductCatalog chargé avec le vrai Luau (bons noms, prix, catégories), syntaxe OK, aucune nouvelle variable globale, 40 ordres mélangés OK.
