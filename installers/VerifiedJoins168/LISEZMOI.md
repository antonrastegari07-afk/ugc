# ☑️ v168 — VerifiedJoins168 : suivi des joueurs VÉRIFIÉS qui rejoignent ton jeu (panneau admin)

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v168.VerifiedJoins168)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v168.VerifiedJoins168)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v168.VerifiedJoins168)("uninstall")` (ou Ctrl+Z).

**Modifiés :** ServerScriptService ▸ **Admin server** (nouveau bloc) et ServerStorage ▸ AdminClientScripts. ▸ **Admin client** (nouvel écran).

## Ce qui change
- Nouveau bouton **☑️ VERIFIED** dans le panneau admin.
- Il liste les joueurs avec le **badge vérifié Roblox** qui ont rejoint ton jeu, **sur tous les serveurs**. Ce sont les 200 derniers, du plus récent au plus ancien.
- Pour chaque joueur : photo, nom, @pseudo, quand il est venu, son nombre de visites, l'icône Roblox Plus s'il l'a, et **🟢 sur ton serveur** s'il est là maintenant.
- Bouton **👤 Profil** : ouvre sa fiche admin complète (comme 👤 PROFILE). Le bouton retour revient à la liste.

## Sécurité / coût
- La liste n'est lisible **que par les admins** (même vérification `isAdmin` que le reste du panneau).
- Rien n'est écrit pour les joueurs non vérifiés.
- Les écritures sont groupées : au plus 1 toutes les 10 s par serveur.
- Si le même joueur rejoint plusieurs fois en 10 min, il n'est compté qu'une fois.
- DataStore utilisé : `VerifiedJoins_v1`.

## Testé
Syntaxe OK, aucune nouvelle variable globale, 40 ordres mélangés OK.
