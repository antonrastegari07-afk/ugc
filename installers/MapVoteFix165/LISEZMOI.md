# 🗳️ v165 — MapVoteFix165 : plus d'erreur rouge pendant le vote de map

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v165.MapVoteFix165)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v165.MapVoteFix165)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v165.MapVoteFix165)("uninstall")` (ou Ctrl+Z).

**Modifié :** StarterPlayerScripts ▸ PVPmapvoting (1 ligne).

## Le problème
- Pendant le vote, l'écran montre le perso du gagnant.
- Le script retenait ce perso **avant** son chargement (textures, jusqu'à 5 s), mais il ne démarrait le chrono qu'**après**.
- Entre les deux, le calcul « heure − rien » faisait l'erreur `PVPmapvoting:549: attempt to perform arithmetic (sub) on number and nil`.
- Cette erreur arrivait **à chaque image**, soit des centaines de lignes rouges, plus un petit lag chez chaque joueur.
- Ce bug existait **avant** la v164 : ce n'est pas l'installeur MapSwap164.

## La correction
- Tant que le perso n'est pas prêt, la caméra du vote reste sur son plan de départ, comme quand le perso n'est pas encore arrivé.
- Dès qu'il est chargé, l'animation démarre comme avant. **Aucun changement visible.**

## Testé
- Syntaxe et désinstallation OK, aucune nouvelle variable globale.
- Les 40 ordres mélangés avec les autres installeurs sont OK.
