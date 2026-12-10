# ⚡ v152 — Moins de pics CPU (surtout mobile)

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v152.Perf152)("check")
require(game.ServerStorage.INSTALLERS_v152.Perf152)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v152.Perf152)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.
Les 14 installeurs v152 marchent ensemble **dans n'importe quel ordre** (testé : installer / retirer chacun sans casser les autres).

**Scripts modifiés :**
- **StarterPlayerScripts ▸ NpcDialog_Client** : **cause principale des pics**. Chaque client fouillait **toute la map** toutes les 3 s, 2 fois, pour trouver les PNJ. Maintenant, une seule liste est tenue à jour par événements (ajout/retrait).
- **StarterGui ▸ UIFocusSystem ▸ FocusEngine** : avant, chaque petit élément d'interface ajouté (popup de dégâts…) relançait un gros recalcul. Maintenant, seulement quand c'est utile (fenêtre ouverte, vraie interface, chemin suivi).
- **StarterGui ▸ UIFocusSystem ▸ UI_FOCUS_CONFIG** : contrôle léger toutes les 0,5 s au lieu de 0,25 s.
- **StarterPlayerScripts ▸ PVPmapvoting** : le texte et le dégradé de la pastille ne sont réécrits que s'ils changent.
- **StarterPlayerScripts ▸ WeaponDeathWatchdog** : le nettoyage pendant la mort est limité à 5 fois par seconde.

Le jeu ne change pas, il est seulement plus léger.
