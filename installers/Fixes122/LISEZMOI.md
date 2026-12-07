# v122 — Fixes122 (lock view réparé)

## Installation (après la v121)

```lua
require(game.ServerStorage.INSTALLERS_v122.Fixes122)("check")
require(game.ServerStorage.INSTALLERS_v122.Fixes122)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v122.Fixes122)("uninstall")` (ou Ctrl+Z).

## Ce qui change

| Script | Modif | Pourquoi |
|---|---|---|
| StarterPlayerScripts ▸ **CursorFreeUI** | Script réécrit. Il n'y a **plus de détection automatique** : seules ces 4 fenêtres libèrent le curseur : `MapVoteGui` (vote de map), `Servers ▸ ShopFrame` (server hop), `KillTopShowcaseUI` (Mk47 top 100) et `EmptyArenaPrompt` (proposition de rejoindre un serveur). | La v121 devinait les fenêtres (grand cadre + fond + bouton). Un élément du HUD a été pris pour une fenêtre, alors le curseur ne se lockait **jamais** et on ne pouvait plus tirer. |

Le script ne regarde que ces 4 interfaces, par événements (aucune boucle). Il remet aussi l'état « curseur libre » à zéro au démarrage.

## Ajouter une fenêtre plus tard

Dans la liste `WINDOWS` en haut de **CursorFreeUI** :

```lua
{ gui = "NomDeLaScreenGui" },                      -- la ScreenGui s'active / se désactive
{ gui = "NomDeLaScreenGui", frame = "NomDuCadre" }, -- la ScreenGui reste active, c'est le cadre qui s'affiche
```

## Tests

1. **Arène, mode lock (B), avec et sans arme** : le curseur est bloqué au centre et caché, la caméra tourne, et tu peux tirer.
2. Pendant le **vote de map** : le curseur apparaît, tu peux voter. Une fois le vote fini, le lock revient tout seul.
3. **Server hop** : ouvre la liste. Le curseur est libre, puis le lock revient à la fermeture.
4. **Mk47** « How to unlock » (E) : pareil.
5. **Serveur vide** (la proposition apparaît) : pareil.
