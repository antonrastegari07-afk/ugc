# 💬 v170 — AdminText170 : bannière Admin Abuse avec fondus des deux côtés, « Pseudo ☑ : message »

Remplace **AdminText169** (mêmes lignes). Si la v169 est installée, retire-la d'abord :
```lua
require(game.ServerStorage.INSTALLERS_v169.AdminText169)("uninstall")
```
Si tu l'oublies, AdminText170 refuse de s'installer et te le rappelle. Rien n'est modifié.

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v170.AdminText170)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v170.AdminText170)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v170.AdminText170)("uninstall")` (ou Ctrl+Z).

**Modifiés :**
- StarterPlayerScripts ▸ **ADMIN ABUSE — CLIENT** (la bannière) ;
- ServerStorage ▸ AdminClientScripts. ▸ **Admin client** (la case où tu écris) ;
- ServerScriptService ▸ **AdminAbuse_Server** (il envoie le badge vérifié avec la bannière).

## Ce qui change par rapport à la v169
- **Espace entre le pseudo et « : »** → `jandel ☑ : Hello world`.
- **Fond comme la référence** : la barre sombre s'efface en **fondu à gauche et à droite**. **Plus de contour.**
- **Badge vérifié à droite du pseudo** quand l'expéditeur est vérifié :
  - expéditeur sur le serveur → on le lit directement ;
  - sinon (ex. l'admin qui a lancé l'événement est parti) → le serveur le demande une fois à Roblox, puis s'en souvient.

## Gardé de la v169
- Photo ronde à gauche, avec un anneau turquoise.
- Pseudo turquoise, message blanc, FredokaOne, contour noir sur le texte.
- La barre prend la largeur du texte ; un message long passe sur plusieurs lignes.
- La case « Message » du panneau admin grandit pendant que tu écris.

## Testé
- Syntaxe OK, aucune nouvelle variable globale.
- Installation et désinstallation dans 40 ordres mélangés avec tous les autres installeurs.
- Aucune boucle.
