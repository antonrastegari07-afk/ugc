# 🪪 v168 — ProfileBadges168 : badge vérifié à gauche du nom, Roblox Plus à droite, fiche VERIFIED bleu et blanc

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v168.ProfileBadges168)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v168.ProfileBadges168)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v168.ProfileBadges168)("uninstall")` (ou Ctrl+Z).

**Modifiés :** StarterPlayerScripts ▸ **PlayerProfileHover** et ServerScriptService ▸ **PUBLIC PROFILE**.

## Ce qui change dans la fiche profil
- **Joueur vérifié** : le **badge vérifié** est collé à **gauche** de son nom.
- **Roblox Plus** : l'icône Roblox Plus est à **droite** du nom. S'il est VIP, elle se place après la couronne VIP.
- **Fiche VERIFIED**, comme la fiche VIP mais en **bleu et blanc** :
  - plaque bleu nuit → bleu ;
  - contour clair ;
  - nom en dégradé blanc → bleu ;
  - anneau d'avatar blanc/bleu qui tourne ;
  - reflet lent ;
  - petites étoiles qui scintillent ;
  - pastille **VERIFIED**.

  Un joueur VIP **et** vérifié a le style bleu, avec la couronne VIP et la pastille VIP.
- Les animations sont des Tweens qui tournent **seulement fiche ouverte**. Elles s'arrêtent à la fermeture (aucune boucle).

## D'où viennent les infos
- **Joueur sur ton serveur** : on lit ce que Roblox donne directement (badge vérifié et Roblox Plus).
- **Joueur ailleurs ou hors ligne** (fiche ouverte depuis un classement) :
  - le badge vérifié est demandé à Roblox par PUBLIC PROFILE ;
  - Roblox Plus est celui de **sa dernière partie** : mémorisé avec son boost, dans la même écriture qu'avant, plus une 1re mémoire 90 s après son arrivée.

## Testé
Syntaxe OK, aucune nouvelle variable globale, 40 ordres mélangés OK.
