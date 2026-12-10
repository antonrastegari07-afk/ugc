# 🧱 v152 — Plus jamais dans le sol après un reload AFK ou un TP checkpoint

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v152.ReloadSafe152)("check")
require(game.ServerStorage.INSTALLERS_v152.ReloadSafe152)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v152.ReloadSafe152)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.
Les 14 installeurs v152 marchent ensemble **dans n'importe quel ordre** (testé : installer / retirer chacun sans casser les autres).

**Scripts modifiés :**
- **ServerScriptService ▸ checkpoints system** :
  - nouvelle vérif « le corps a de la place » au-dessus du sol ;
  - les checkpoints enfoncés dans le décor sont corrigés vers le sol au-dessus ;
  - au retour d'un reload AFK : la position est revérifiée sur le nouveau serveur, la zone est chargée (`RequestStreamAroundAsync`), et l'anti-fly reçoit 8 s de grâce. Si la position n'est pas sûre, le joueur va à son checkpoint.
- **StarterPlayerScripts ▸ SafeTPClient** : en mode strict, le joueur reste tenu en l'air (jusqu'à 4 s) tant qu'un **vrai sol** n'est pas chargé sous lui.
- **ServerScriptService ▸ tp1v1 new gestion** : la sortie d'arène (vers le checkpoint ou le spawn) passe par le téléport sûr.
- **ServerScriptService ▸ skipobby receip dev product** : le skip passe aussi par le téléport sûr.

**Pourquoi.** Le joueur pouvait arriver avant que le décor soit chargé, ou sur une position enregistrée dans un mur. Il tombait alors dans le sol, et l'anticheat le voyait voler ou traverser, ce qui menait au ban.
