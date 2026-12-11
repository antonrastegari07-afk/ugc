# ⛔ v152 — Restriction PvP temporaire des tricheurs

> ⚠️ **Remplacé par PvPRestrict158 (v158)**. Désinstalle PvPRestrict152, puis installe PvPRestrict158 (les données des joueurs sont gardées).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v152.PvPRestrict152)("check")
require(game.ServerStorage.INSTALLERS_v152.PvPRestrict152)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v152.PvPRestrict152)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.
Les 14 installeurs v152 marchent ensemble **dans n'importe quel ordre** (testé : installer / retirer chacun sans casser les autres).

**Créés :**
- **ServerScriptService ▸ PvPRestrict152** (Script serveur) ;
- **StarterPlayerScripts ▸ PvPRestrictNotice152** (affiche le message).

**Modifiés :**
- **ServerScriptService ▸ anti fly/tp server** : signale les détections **sûres** (confiance ≥ 80), seulement pendant le PvP.
- **ServerScriptService ▸ tp1v1 new gestion** : entrée dans l'arène refusée si le joueur est restreint. Un joueur restreint pendant un match est sorti de l'arène.
- **ServerScriptService ▸ cross-server 1v1** : le bouton Join affiche « PvP Restricted ».

**Règles :**
- 3 détections sûres en 10 min → restriction.
- Durées : **15 min**, puis **1 h**, puis **24 h**.
- Après 4 restrictions : **ban du PvP**.
- L'historique est oublié après 30 jours sans problème.

Le message est toujours le même, avec le temps restant et « If you think this is a mistake, please contact our support team. ». Rien d'autre n'est touché : ni points, ni obby, ni UGC.

**Commandes admin** (console serveur) :
```lua
_G.PvPRestrict.Info(userId)   -- voir l'état d'un joueur
_G.PvPRestrict.Clear(userId)  -- tout effacer (erreur de détection)
```
Réglages en haut du script `PvPRestrict152` (`CONFIG`).
