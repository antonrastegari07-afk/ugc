# 📘 v160 — HowToPlay160 : caméra fiable, pas de recherche d'angle, zoom plus doux, flou plus proche

> ⚠️ **Remplacé par HowToPlay161 (v161)**. Désinstalle HowToPlay160, puis installe HowToPlay161.

Remplace **HowToPlay159** (et les versions 152 à 156). Même effet qu'en v159 (d'après la vidéo de référence), avec les corrections des tests.

## Installation (dans l'ordre)
1. Retirer l'ancienne version :
```lua
require(game.ServerStorage.INSTALLERS_v159.HowToPlay159)("uninstall")
```
2. Installer :
```lua
require(game.ServerStorage.INSTALLERS_v160.HowToPlay160)()
```
Vérifier avant (facultatif) : `require(game.ServerStorage.INSTALLERS_v160.HowToPlay160)("check")`.
Désinstaller : `require(game.ServerStorage.INSTALLERS_v160.HowToPlay160)("uninstall")` (ou Ctrl+Z).

## Ce qui change depuis la v159
- **Pas de place derrière le joueur :**
  - on ne tourne plus pour chercher un autre angle ;
  - on garde le comportement d'avant : pas de recul, les panneaux suivent la fenêtre et glissent sur les côtés à la fermeture.
- **Caméra fiable :**
  - la caméra n'est plus jamais mise en mode figé (`Scriptable`). Elle reste celle de Roblox, et le script pose seulement la vue par-dessus tant que la fenêtre est ouverte ;
  - à la fermeture, il arrête simplement : il n'y a rien à rendre, donc rien ne peut rester figé ;
  - avant : si un autre script bougeait la caméra pendant l'ouverture, elle pouvait rester figée jusqu'à quitter le jeu ;
  - filet à chaque image : si la fenêtre n'est plus vraiment à l'écran (cachée, détruite, déplacée…), tout est rendu tout de suite (vue, déplacements, souris) ;
  - les essais pour figer la vue sont limités à 12 s ;
  - une cinématique (PNJ, tutoriel, mort) qui prend la caméra n'est jamais bloquée.
- **Zoom plus doux et plus lent :** une vraie courbe de vitesse.
  - vitesse = 20·t·(1−t)³ ; position = 1 − (1−t)⁴·(1+4t) ;
  - la caméra part de l'arrêt, sans à-coup, et atteint sa vitesse maximale à 25 % du trajet ;
  - elle freine ensuite longuement et s'arrête en douceur ;
  - durée : 0,1 s de pause, puis 1,4 s (avant : 0,85 s avec un départ brusque).
- **Flou (quand les panneaux sont là) :**
  - seulement 1 stud net autour des panneaux (avant : 3) ;
  - intensité au maximum ;
  - le flou commence juste derrière les panneaux ;
  - c'est toujours un seul effet, donc pas plus coûteux, et la garde GPU reste.

## Vérifié
- Syntaxe et désinstallation au caractère près.
- Aucune nouvelle variable globale.
- Aucune boucle permanente : le vol est branché 1,5 s au plus.
- Aucun point touché.

## À tester
1. **Join en plein air :** caméra reculée, puis X ou Play : la caméra avance doucement et les panneaux passent sur les côtés.
2. **Join dans un endroit fermé :** pas de recul, et les panneaux glissent sur les côtés comme avant.
3. **Ouvrir et fermer le How to Play plusieurs fois** (bouton du haut, Tutorial, mort, réapparition) : la caméra et les déplacements reviennent toujours.
