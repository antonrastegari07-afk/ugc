# ⚡ v186 — ShopLag186 : les shops fermés ne coûtent plus rien au chargement

## Installation (dans Studio, sur une COPIE d'abord)
```lua
require(game.ServerStorage.INSTALLERS_v186.ShopLag186)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v186.ShopLag186)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v186.ShopLag186)("uninstall")` (ou Ctrl+Z).
Indépendant de v184 et v185 (pas les mêmes scripts) : l'ordre d'installation ne compte pas.

## 🔍 Ce que la sonde 185 a montré
Le gros pic des 3 premières secondes, c'est **les glows** (contours lumineux) des shops, construits alors que
les shops sont fermés :
- **Shop UGC** : chaque item a sa carte « sélectionnée » avec un GLOW (~85 à 110 éléments chacun).
  ~120 items → **~12 000 éléments** au chargement. Puis l'écran change de taille au démarrage
  (et à chaque rotation sur téléphone) → **les 120 glows sont refaits** : encore ~12 000. D'où 11 034 + 13 079.
- **Shop / PointsShop** : 16 glows LED (~250 à 350 éléments chacun), même chose, en double.
- Daily tool, Rebirth et VIP offer ont aussi un glow, construit pour rien tant qu'ils sont fermés.

## ⚡ Ce qui change (ReplicatedStorage > GlowEngine)
- Un glow est construit **la première fois qu'il est vraiment à l'écran** (shop ouvert, item sélectionné).
  Shop fermé = 0 élément créé.
- Si l'écran change de taille pendant qu'il est caché, il est refait **seulement à la prochaine ouverture**.
- Même rendu qu'avant une fois affiché (mêmes couleurs, LED, shimmer, étincelles).
- Un glow hors de l'interface joueur (SurfaceGui, etc.) garde l'ancien comportement.
- À la 1re ouverture du Shop, ses glows visibles se construisent à ce moment-là (une seule fois).

## 🌀 Shop UGC (UGC SHOP GENERATOR)
Les ~120 dégradés bleus des cartes tournaient en boucle même shop fermé. Ils sont **en pause quand le shop est
fermé** et repartent à l'ouverture.

## ✅ Pas touché
- **WeaponAnimStudio** : c'est ton éditeur d'animations d'armes. En vrai serveur, seuls les admins le reçoivent
  (ADMIN TOOLS GIVER) ; en Studio tout le monde l'a, c'est pour ça qu'il apparaît dans ta mesure.
  Les joueurs normaux ne le paient pas.
- Les cartes du shop UGC elles-mêmes (~5 000 éléments) : rien changé, elles servent aux achats et au stock.

## 🔬 Mesure
Garde la sonde JoinLagProbe185 (déjà installée), rejoue en Studio et envoie-moi la console (F9).
On devrait voir UGCshop vers ~5 000 au lieu de ~24 000, et Shop / PointsShop beaucoup plus bas.
