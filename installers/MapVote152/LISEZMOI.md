# 🗳️ v152 — Vote de map : toutes les UI cachées sauf le vote + Leave

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v152.MapVote152)("check")
require(game.ServerStorage.INSTALLERS_v152.MapVote152)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v152.MapVote152)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.
Les 14 installeurs v152 marchent ensemble **dans n'importe quel ordre** (testé : installer / retirer chacun sans casser les autres).

**Scripts modifiés :**
- **StarterGui ▸ UIFocusSystem ▸ UI_FOCUS_CONFIG** : le vote de map devient une « fenêtre ». Pendant le vote, tout le reste est caché : HUD, boutons, inventaire…
- **StarterPlayerScripts ▸ PVPmapvoting** :
  - le bouton **Exit Arena** est collé à **droite** du panneau de vote, avec le même look que le vrai bouton ;
  - le panneau garde la place des deux côtés pour que le bouton ne sorte jamais de l'écran.

À la fin du vote, toutes les interfaces reviennent comme avant.
