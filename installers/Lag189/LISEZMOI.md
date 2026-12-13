# ⚡ v189 — Lag189 : les cartes du shop UGC ne sont plus construites d'un bloc à l'arrivée

## Installation (dans Studio, sur une COPIE d'abord)
```lua
require(game.ServerStorage.INSTALLERS_v189.Lag189)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v189.Lag189)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v189.Lag189)("uninstall")` (ou Ctrl+Z).
⚠️ Il faut la v186 et la v187 déjà installées (même script : UGC SHOP GENERATOR).

## 🔍 Ce que la sonde après v188 a montré
86 717 → 16 852 éléments au total, tout est fluide après 3 s ✅
Reste la 1re seconde (677 ms) : les ~120 cartes du shop UGC (4 794 éléments) se construisent
toutes dans la même image, en plus de la map qui arrive et des interfaces de Roblox.

## ⚡ Ce qui change (UGC SHOP GENERATOR)
- Les cartes se construisent par petits morceaux : ~8 ms de travail par image, puis la suite à l'image d'après.
  Un PC rapide en fait plus par image, un téléphone moins. Le shop est fermé à ce moment-là, rien ne change à l'écran.
- Si le serveur annonce un item épuisé pendant la construction, la carte est bien grisée (avant, le code
  remettait « en stock » à la construction ; ça ne pouvait pas arriver tant que tout se faisait d'un bloc).
- Grille, stock, likes, achats : même code qu'avant.

## ✅ Pas touché
- **SettingsUI (808)** : c'est la fenêtre des réglages (2 500 lignes) qui applique aussi tes réglages au démarrage.
  La construire seulement à l'ouverture demanderait de la réécrire : trop risqué pour ~800 éléments.
- **Shop (777) et la moitié de Quest (379)** : ce sont les interfaces posées dans StarterGui, Roblox les copie
  lui-même à l'arrivée. Aucun script à alléger là.
- **ChristmasEventUI** : event en cours.
- Particules et décor d'Halloween.

## 🔬 Mesure
Relance la sonde JoinLagProbe185. À la 1re seconde, UGCshop devrait passer de ~4 800 à beaucoup moins,
et le reste arriver aux secondes 1-2.
