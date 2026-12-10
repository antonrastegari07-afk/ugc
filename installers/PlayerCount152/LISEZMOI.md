# 👥 v152 — Compteur de joueurs (tous les serveurs) dans le panel admin

> ⚠️ **Remplacé par PlayerCount154 (v154)** (statut AFK fiable, même historique). Désinstalle PlayerCount152, puis installe PlayerCount154.

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v152.PlayerCount152)("check")
require(game.ServerStorage.INSTALLERS_v152.PlayerCount152)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v152.PlayerCount152)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.
Les 14 installeurs v152 marchent ensemble **dans n'importe quel ordre** (testé : installer / retirer chacun sans casser les autres).

**Créés :**
- **ServerScriptService ▸ PlayerCount152** (Script serveur) ;
- **StarterPlayerScripts ▸ PresenceIdle152** (dit au serveur si le joueur est AFK : 2 min sans rien toucher).

**Modifié :** **ServerStorage ▸ AdminClientScripts. ▸ Admin client** : nouvel onglet **👥 En ligne**.

**Ce que tu vois :**
- **Maintenant** : total, PvP, obby et AFK, sur **tous** les serveurs.
- **Historique** : par heure pour aujourd'hui, par jour sinon. Le graphique est empilé : PvP rouge, obby vert, AFK gris.

**Coût (presque rien) :**
- Chaque serveur écrit 1 petite ligne MemoryStore par minute.
- Toutes les 5 min, **un seul** serveur fait le total et l'écrit en DataStore.
- L'historique est gardé 120 jours.
- Seuls les admins peuvent lire, avec la même liste que l'onglet STATS. Studio ne fait que lire.
