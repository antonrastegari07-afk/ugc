# 📘 v164 — HowToPlay164 : panneaux How to Play fiables + plus d'espace au bord

Remplace **HowToPlay162** (et les versions 152 à 161).

## Installation (dans l'ordre)
1. Retirer l'ancienne version :
```lua
require(game.ServerStorage.INSTALLERS_v162.HowToPlay162)("uninstall")
```
2. Vérifier :
```lua
require(game.ServerStorage.INSTALLERS_v164.HowToPlay164)("check")
```
3. Installer :
```lua
require(game.ServerStorage.INSTALLERS_v164.HowToPlay164)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v164.HowToPlay164)("uninstall")` (ou Ctrl+Z).

Si HowToPlay162 (ou une version plus ancienne) est encore là, le `check` le dit et refuse d'installer : il n'y a jamais de doublon.

## Le problème
- Les panneaux pub disparaissaient parfois **une fraction de seconde puis plus du tout**. Par exemple, quand la vue était coupée un court instant (respawn, caméra qui bouge), ou quand un seul contrôle « raté » les cachait.
- La caméra pouvait **sauter** quand l'intro se relançait.
- Les panneaux étaient **trop près du bord de l'écran**, surtout sur téléphone avec encoche.
- En 162, la vérification des règles pub de Roblox (PolicyService) était restée désactivée par erreur.

## La correction
- **Tolérance de 0,35 s** : une coupure très courte ne ferme plus l'intro.
- **Un panneau visible n'est caché qu'après 2 contrôles ratés de suite**, et non plus 1. Fini le clignotement.
- **Caméra sans saut** :
  - glissement de 0,6 s quand l'intro revient ;
  - 2 nouveaux essais (0,35 s puis 1 s) si les panneaux n'ont pas pu se poser ;
  - **si les panneaux ne peuvent vraiment pas apparaître → ouverture normale** du menu How to Play, comme sans pub.
- **Plus d'espace au bord** :
  - marge de 10 % de chaque côté ;
  - les panneaux un peu plus petits quand ils sont inclinés ;
  - la **zone sûre de l'appareil** est respectée (encoche, barre du téléphone).
- **Vérification PolicyService réactivée** : aucun panneau pour un joueur qui n'a pas le droit de voir de la pub.
- **Inchangé** :
  - murs rendus invisibles pour ce joueur seulement (comme en 162) ;
  - jamais de caméra figée ;
  - aucun point touché.

## Vérifié
- Relecture complète du script (trop d'API Roblox pour une simulation fidèle).
- Syntaxe, aucune nouvelle variable globale, aucune boucle permanente (la caméra n'est suivie que pendant l'intro).
- Installation et désinstallation au caractère près, mélangées avec les 8 autres installeurs v164.

## À tester
1. Rejoindre : les 2 panneaux sont là, avec une marge visible au bord de l'écran (essaie sur téléphone).
2. Mourir ou respawn pendant l'intro : les panneaux ne clignotent pas.
3. Rejoindre dans un coin très fermé : si les panneaux ne rentrent pas, le How to Play s'ouvre normalement, sans saut de caméra.
