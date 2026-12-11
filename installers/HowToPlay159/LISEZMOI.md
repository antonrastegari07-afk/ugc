# 📘 v159 — HowToPlay159 : caméra reculée au join, panneaux posés dans le décor, la caméra avance à la fermeture

> ⚠️ **Remplacé par HowToPlay160 (v160)**. Désinstalle HowToPlay159, puis installe HowToPlay160.

Remplace **HowToPlay156** (et les versions 152 à 155). Fait d'après la vidéo de référence, analysée image par image.

## Installation (dans l'ordre)
1. Retirer l'ancienne version :
```lua
require(game.ServerStorage.INSTALLERS_v156.HowToPlay156)("uninstall")
```
2. Installer :
```lua
require(game.ServerStorage.INSTALLERS_v159.HowToPlay159)()
```
Vérifier avant (facultatif) : `require(game.ServerStorage.INSTALLERS_v159.HowToPlay159)("check")`.
Désinstaller : `require(game.ServerStorage.INSTALLERS_v159.HowToPlay159)("uninstall")` (ou Ctrl+Z).

## Ce que montre la vidéo de référence
- **Menu ouvert :**
  - la caméra est fixe, loin derrière et au-dessus du joueur ;
  - les 2 panneaux sont dans le décor, juste devant la caméra ;
  - l'image est nette, sans flou.
- **Clic sur le X :** le menu disparaît, puis la caméra et les panneaux restent immobiles environ 0,1 s.
- **Ensuite :**
  - la caméra avance vers le joueur, vite au début puis en ralentissant, pendant environ 0,8 s ;
  - les panneaux restent à leur place dans le monde : la caméra passe entre eux et ils sortent par les côtés en environ 0,2 s ;
  - on croit qu'ils font partie du décor.

## Ce que fait la v159
- **1re ouverture de la partie (au join) seulement :**
  - la caméra est reculée (38 studs, un peu plus haut, regard vers le bas) ;
  - les panneaux sont posés dans le décor, à la même place à l'écran qu'avant ;
  - pas de flou.
- **Fermeture de ce How to Play** (X, Play, Tutorial…) :
  - la fenêtre part vite (0,14 s) ;
  - après 0,1 s, la caméra avance jusqu'à la caméra normale (0,85 s) ;
  - les panneaux restent sur place et sortent par les côtés, puis sont rangés quand ils ne sont plus visibles ;
  - le joueur peut bouger tout de suite.
- **Ouvertures suivantes** (bouton du haut) : la fenêtre s'ouvre normalement, sans recul et sans panneaux pub.
- **Endroit fermé :**
  - la place de la caméra reculée est testée avec une sphère : d'abord vers l'arrière, puis d'autres angles, puis plus haut ;
  - pas assez de place → pas de recul, et les panneaux se comportent comme en v156 ;
  - un panneau qui ne serait pas dépassé par la caméra n'est pas posé.
- **Zoom FOV de UIFocus :** coupé pour ce menu, car la référence n'en a pas (seule la caméra avance).
- **Inchangé :**
  - les panneaux partent seulement si le joueur est AFK ;
  - arrivée par reload AFK : aucune pub sans vraie action ;
  - la règle PolicyService est gardée.

## Créés / modifiés
- **Créés :**
  - `StarterPlayerScripts ▸ HowToPlay159` ;
  - `ServerScriptService ▸ HowToPlayJoin159` ;
  - `Workspace ▸ HowToPlayAds159` (les 2 panneaux, rangés dans le ciel).
- **Modifiés :**
  - `UI_FOCUS_CONFIG` : pour ce menu, pas de flou de UIFocus et pas de zoom FOV ;
  - `animations` du How to Play : mêmes changements qu'en v156.

## Vérifié
- Syntaxe et désinstallation au caractère près.
- Aucune nouvelle variable globale.
- Aucune boucle permanente : le vol de caméra est branché seulement pendant 0,95 s.
- Aucun point touché.

## À tester
1. Rejoindre le jeu : caméra reculée et panneaux sur les côtés → cliquer sur X ou Play : la fenêtre part, la caméra avance, les panneaux passent sur les côtés.
2. Rouvrir le How to Play avec le bouton du haut : ouverture normale, sans recul et sans pubs.
3. Apparaître dans un endroit fermé : pas de caméra dans un mur. Selon la place, le recul est plus court, se fait d'un autre angle, ou n'a pas lieu.
