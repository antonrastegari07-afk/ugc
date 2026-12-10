# 📦 v154 — 2 installeurs (fichier INSTALLERS_v154.rbxmx)

| Installeur | Remplace | En bref |
|---|---|---|
| HowToPlay154 | HowToPlay153 | GPU allégé (un seul flou + garde auto), panneaux 16:9 plus grands, boutons sans contour, pubs seulement après une vraie action |
| PlayerCount154 | PlayerCount152 | Statut AFK fiable : AFK dès l'arrivée d'un reload AFK jusqu'à une vraie action, aucun message perdu, même historique |

Ordre (une ligne à la fois) :
```lua
require(game.ServerStorage.INSTALLERS_v153.HowToPlay153)("uninstall")
```
```lua
require(game.ServerStorage.INSTALLERS_v152.PlayerCount152)("uninstall")
```
```lua
require(game.ServerStorage.INSTALLERS_v154.HowToPlay154)()
```
```lua
require(game.ServerStorage.INSTALLERS_v154.PlayerCount154)()
```
