# 💬 v169 — AdminText169 : nouvelle bannière Admin Abuse + case « Message » qui s'agrandit

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v169.AdminText169)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v169.AdminText169)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v169.AdminText169)("uninstall")` (ou Ctrl+Z).

**Modifiés :**
- StarterPlayerScripts ▸ **ADMIN ABUSE — CLIENT** (la bannière) ;
- ServerStorage ▸ AdminClientScripts. ▸ **Admin client** (la case où tu écris).

## La bannière (style de ta référence)
Aperçu : `apercu.png` (dessin approximatif ; dans le jeu, la photo est le vrai avatar).

- Barre sombre arrondie et sobre : plus de reflet qui passe, plus de halo, plus de contour arc-en-ciel.
- **[photo ronde] Pseudo ☑ : message**
  - photo de profil de l'expéditeur à gauche, avec un anneau turquoise ;
  - **pseudo en turquoise** ;
  - badge vérifié après le pseudo, si l'expéditeur est vérifié et sur le serveur ;
  - **message en blanc** ;
  - tout en **FredokaOne**, avec un contour noir.
- La barre prend la **largeur du texte**. Un message long passe sur 2 ou 3 lignes et la taille baisse un peu pour **tout afficher**.
- La ligne titre « OWNER » disparaît : le pseudo fait office de titre.
- Ce qui ne change pas :
  - entrée et sortie animées, empilement ;
  - son et confettis des cadeaux ;
  - option « Rainbow message ».
  - Pour un cadeau, seul l'anneau de la photo est arc-en-ciel.

## La case « Message » du panneau admin
Avant, sur PC, un message long était coupé à droite pendant que tu l'écrivais.
Maintenant, pour les textes longs (message, annonces) :
- le texte passe à la ligne ;
- la case **grandit** pendant que tu écris.

Tu vois donc tout ton message. Les petites cases (titre, nom…) ne changent pas.

## Testé
- Syntaxe OK, aucune nouvelle variable globale.
- Installation et désinstallation testées dans 40 ordres mélangés avec tous les autres installeurs.
- Aucune boucle : tout est calculé au moment de l'affichage ou quand le texte change.
