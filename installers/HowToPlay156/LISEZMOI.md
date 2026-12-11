# 📘 v156 — HowToPlay156 : sortie fluide, panneaux tournés comme la référence, rangés seulement si AFK

> ⚠️ **Remplacé par HowToPlay159 (v159)**. Désinstalle HowToPlay156, puis installe HowToPlay159.

Remplace **HowToPlay155** (et les 152 à 154).

## Installation (une ligne à la fois)
```lua
require(game.ServerStorage.INSTALLERS_v155.HowToPlay155)("uninstall")
```
```lua
require(game.ServerStorage.INSTALLERS_v156.HowToPlay156)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v156.HowToPlay156)("uninstall")` (ou Ctrl+Z).

## Créés / modifiés
- **Créé : StarterPlayerScripts ▸ HowToPlay156** (LocalScript).
- **Créé : ServerScriptService ▸ HowToPlayJoin156** (Script) : dit si le joueur vient de lancer le jeu ou s'il arrive d'un téléport.
- **Créé : Workspace ▸ HowToPlayAds156** : les 2 panneaux pub (8,4 × 4,725 studs).
- **Modifié : How to Play ▸ … ▸ animations** : plus de chute avec rebond.
- **Modifié : UI_FOCUS_CONFIG** : `BlurSize = 0` pour le How to Play.

## Ce qui change par rapport à la 155
- **Sortie fluide :**
  - la vraie fenêtre rapetisse doucement jusqu'à disparaître (0,24 s) ;
  - plus de copie, donc plus d'éléments qui se déforment ni d'arrêt brusque au milieu de l'écran ;
  - les panneaux pub glissent hors de l'écran, chacun vers son côté (0,32 s, doux au départ).
- **Panneaux tournés comme sur la référence :**
  - le bord extérieur est un peu plus proche (8°) ;
  - le côté intérieur est un tout petit peu plus haut (1,5°).
  - Réglable en haut du script : `ADS.Tilt` et `ADS.Roll`.
- **Les panneaux restent tant que la fenêtre est ouverte.** Ils partent seulement si le joueur est AFK :
  - 2 min sans vraie action (même règle que le compteur) ;
  - ou arrivé par un reload AFK sans avoir rien touché.
  - Ils ne partent plus quand on change de fenêtre sur PC, ni après 60 s.
- **L'ouverture ne change pas.**

## « Roblox interdit les pubs pour ce joueur »
- Roblox nous le dit vraiment, joueur par joueur (`PolicyService`) : par exemple dans certains pays.
- Ces joueurs ne reçoivent jamais de pub : le panneau resterait noir, et la doc Roblox demande de ne pas leur montrer d'emplacement pub.
- C'est gardé par défaut. `ADS.RespectPolicy = false` en haut du script pour ne plus vérifier.

## À tester
1. Ferme avec Play, Tutorial et le bouton du haut : la fenêtre rapetisse sans se déformer, et les panneaux glissent sur les côtés.
2. Les panneaux sont un peu tournés, comme sur l'image de référence.
3. Change de fenêtre sur PC : les panneaux restent.
4. Ne touche à rien pendant 2 min : les panneaux glissent dehors. Touche une touche : ils reviennent.
