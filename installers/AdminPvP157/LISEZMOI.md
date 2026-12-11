# 🛠️ v157 — AdminPvP157 : texte d'appel PvP + fly admin F on/off + accueil admin sur une seule liste

## Installation (une seule commande)
```lua
require(game.ServerStorage.INSTALLERS_v157.AdminPvP157)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v157.AdminPvP157)("uninstall")` (ou Ctrl+Z).

## Créés / modifiés
- **Créé : StarterPlayerScripts ▸ PvPAppeal157** (LocalScript) : ajoute le texte d'appel dans la fenêtre « PvP RESTRICTED / BANNED » de PvPRestrict152, sans toucher à PvPRestrict152.
- **Modifié : ServerStorage ▸ AdminClientScripts ▸ Admin client** : 3 petits changements (fly ×2, accueil).

## Ce que ça change
- **Fenêtre PvP restreint / banni :**
  - nouvelle phrase, comme dans la fenêtre UGC restreinte : *« If you believe this is a mistake, please DM us and include evidence — a short video of your gameplay is best. We review every appeal by hand. »* ;
  - la fenêtre est un peu plus grande, et le texte s'adapte à la place.
- **Fly admin :**
  - **F** arrête le fly, et **F** le rallume ;
  - pour éviter un fly par accident (F sert aussi au jetpack et à la cachette), F ne le rallume que si tu l'as allumé au moins une fois depuis le panel pendant la partie.
- **Accueil du panel admin :**
  - plus de catégories : **toutes les sections sur la même liste** qui défile ;
  - la recherche reste.

## À tester
1. Joueur restreint du PvP (ou `_G.PvPRestrict` en test) : la fenêtre montre la nouvelle phrase.
2. Panel ▸ ✈️ FLY ▸ « Fly me », puis F (arrêt), puis F (le fly revient).
3. Accueil du panel : tous les boutons sur une seule liste.
