# 🌐 v152 — Bouton « Yes / FIND MATCH » → panel des serveurs + boutons Join

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v152.ServerPanel152)("check")
require(game.ServerStorage.INSTALLERS_v152.ServerPanel152)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v152.ServerPanel152)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.
Les 14 installeurs v152 marchent ensemble **dans n'importe quel ordre** (testé : installer / retirer chacun sans casser les autres).

**Scripts modifiés :**
- **StarterGui ▸ UIFocusSystem ▸ UI_FOCUS_CONFIG** : le fond invisible du panel des serveurs (`ServerBrowserOverlay`) n'est plus traité comme une notification. Avant, il était remonté **au-dessus** du panel et bloquait les clics.
- **StarterPlayerScripts ▸ EmptyArenaPrompt** : « Yes » ouvre le panel des serveurs, puis vérifie qu'il est vraiment à l'écran.
- **StarterPlayerScripts ▸ 1v1 cross server local** : les boutons Join ont maintenant :
  - le son de clic et le son de survol ;
  - un appui visible (le bouton s'enfonce) ;
  - un texte d'état sur le bouton : *Joining…*, *Teleporting...*, *Full*, *Please wait*, *PvP Restricted*…
- **ServerScriptService ▸ cross-server 1v1** : le serveur répond toujours au bouton. Avant, quand il ne répondait pas, le bouton restait bloqué 15 s. La raison envoyée est un texte fixe, rien d'autre.
