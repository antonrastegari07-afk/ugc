# v140 — Fixes140 : What's New pleine hauteur sur mobile, comme Settings

> ✅ **À installer APRÈS la v139** (ordre : … → v138 → v139 → v140).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v140.Fixes140)("check")
require(game.ServerStorage.INSTALLERS_v140.Fixes140)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v140.Fixes140)("uninstall")` (ou Ctrl+Z). Tout revient comme en v139.
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.

Ce changement est 100 % côté client et ne touche que l'affichage : pas de points gagnés ou perdus, pas de boucle, rien d'envoyé au serveur.

## What's New sur mobile : même règle que Settings (v139) et le panneau Streak

- Le panneau prend **toute la hauteur de l'écran**, avec 12 px en haut et en bas, et il est centré.
- La **largeur ne grandit pas** : elle reste limitée pour ne **pas passer sur les boutons noirs de Roblox**, en haut à gauche.
- Toute la place gagnée rallonge le **fil des publications**, donc on en voit plus d'un coup.
- **PC et console : rien ne change.** Le réglage s'applique aussi au téléphone simulé dans Studio, et à tout écran de moins de 560 px de haut.

| Script | Modif |
|---|---|
| StarterPlayerScripts ▸ **EVENT INFO** (What's New) | U8 : nouvelle taille du panneau sur mobile. |
