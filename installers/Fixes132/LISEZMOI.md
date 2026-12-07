# v132 — Fixes132 : ordre des Settings + écran de chargement propre

Indépendante des autres versions : elle peut s'installer à n'importe quel moment.

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v132.Fixes132)("check")
require(game.ServerStorage.INSTALLERS_v132.Fixes132)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v132.Fixes132)("uninstall")` (ou Ctrl+Z).

## Scripts modifiés et pourquoi

| Script | Modif | Pourquoi |
|---|---|---|
| ReplicatedStorage ▸ **SettingsConfig** | H1 : les onglets sont maintenant **Audio · Display · Combat · Performance**. | Demandé : Audio et Display avant Combat. Les réglages eux-mêmes ne changent pas : seul l'ordre change. |
| StarterPlayerScripts ▸ **SettingsUI** | H2 : le texte **FPS / PING** (si le joueur l'a activé) ne s'affiche pas pendant l'écran de chargement. Il apparaît à la fin du chargement. | Il était créé caché, puis allumé par le réglage du joueur **après** que l'écran de chargement avait caché les autres interfaces. Il passait donc au travers. |
| StarterPlayerScripts ▸ **CustomBackpack** | H3 : l'**inventaire** est caché pendant l'écran de chargement, puis réapparaît à la fin. | CustomBackpack se rallume tout seul quand un autre script l'éteint (pour imiter l'inventaire de Roblox). L'écran de chargement ne pouvait donc pas le cacher. Maintenant, c'est l'inventaire lui-même qui attend la fin du chargement. |

**Fin du chargement** = le moment où le noir commence à s'enlever, en même temps que toutes les autres interfaces.

Il n'y a **aucune boucle** : tout fonctionne avec 2 événements (la fin de l'écran de chargement, et l'attribut `LoaderRevealed`).

## Tests

1. **Rejoins le jeu** : pendant le chargement, il n'y a ni inventaire ni FPS / ping, même avec « Show FPS & Ping » activé. Les deux apparaissent à la fin.
2. **Ouvre Settings** : l'ordre des onglets est Audio, Display, Combat, Performance.
