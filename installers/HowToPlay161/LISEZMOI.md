# 📘 v161 — HowToPlay161 : panneaux fiables au début, recul un peu plus haut si besoin, plus de flou, zoom 1,1 s

> ⚠️ **Remplacé par HowToPlay162 (v162)**. Désinstalle HowToPlay161, puis installe HowToPlay162.

Remplace **HowToPlay160** (et les versions 152 à 159).

## Installation (dans l'ordre)
1. Retirer l'ancienne version :
```lua
require(game.ServerStorage.INSTALLERS_v160.HowToPlay160)("uninstall")
```
2. Installer :
```lua
require(game.ServerStorage.INSTALLERS_v161.HowToPlay161)()
```
Vérifier avant (facultatif) : `require(game.ServerStorage.INSTALLERS_v161.HowToPlay161)("check")`.
Désinstaller : `require(game.ServerStorage.INSTALLERS_v161.HowToPlay161)("uninstall")` (ou Ctrl+Z).

## Ce qui change depuis la v160
- **Panneaux qui n'apparaissaient pas au début (cause trouvée) :**
  - le jeu est en **StreamingEnabled** : le modèle des panneaux arrive chez le joueur un peu après l'ouverture du How to Play, et avant, rien ne les replaçait ensuite ;
  - maintenant, son arrivée relance le placement ;
  - les murs invisibles (pièces transparentes) ne bloquent plus un panneau ;
  - si quelque chose cache un panneau à sa taille idéale, il est essayé 25 % plus grand, donc plus près de la caméra.
- **Pas de place derrière :**
  - la caméra essaie un peu plus haut, dans le même axe : 22°, puis 30°, puis 38° vers le bas ;
  - 38° est la limite : la vue reste toujours en diagonale, jamais vue du dessus ;
  - vraiment pas de place → comportement d'avant (pas de recul, les panneaux glissent sur les côtés).
- **Plus de flou :**
  - le flou de profondeur est maintenant aussi présent quand la caméra est reculée ;
  - il ne reste que 0,8 stud net autour des panneaux, avec l'intensité au maximum ;
  - c'est toujours un seul effet (aucun coût en plus), et la garde GPU reste.
- **Zoom :** 1,1 s, entre l'ancien (0,85 s) et le dernier (1,4 s), avec la même courbe douce.
- **Bug corrigé :** la limite des essais pour figer la vue ne marchait pas en v160. Maintenant : 40 essais rapides (12 s), puis 1 essai toutes les 1,5 s, tant que la fenêtre est ouverte.

## Vérifié
- Syntaxe et désinstallation au caractère près.
- Aucune nouvelle variable globale.
- Aucune boucle permanente.
- Aucun point touché.
- La caméra n'est toujours jamais figée en `Scriptable`.

## À tester
1. **Rejoindre plusieurs fois :** les panneaux apparaissent à chaque fois, même si le jeu charge lentement.
2. **Join près d'un mur ou sous un toit bas :** recul plus haut, ou comportement d'avant s'il n'y a vraiment pas de place.
3. **Fermer :** zoom de 1,1 s, doux.
