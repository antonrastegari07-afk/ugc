# 🎒 v152 — Plus de trous dans la barre d'inventaire

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v152.InvFix152)("check")
require(game.ServerStorage.INSTALLERS_v152.InvFix152)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v152.InvFix152)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.
Les 14 installeurs v152 marchent ensemble **dans n'importe quel ordre** (testé : installer / retirer chacun sans casser les autres).

**Script modifié :** **StarterPlayerScripts ▸ CustomBackpack** (1 changement à la fin du calcul des cases).

Les cases de la barre (1 à 10) sont **tassées à gauche**, dans le même ordre. Avant, une arme retirée ou rendue par le serveur laissait une case vide au milieu. Les cases au-delà de 10 (inventaire ouvert) ne changent pas.
