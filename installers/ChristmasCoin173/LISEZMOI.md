# 🪙 v173 — ChristmasCoin173 : la pièce de Noël 3D à sa place

Le pass cherche la pièce dans **ReplicatedStorage ▸ ChristmasEventAssets ▸ ChristmasCoin**.
Ce dossier n'existait pas dans ton jeu, alors le pass affichait la pièce de secours dessinée en jeu.

## Avant l'installeur
1. Onglet **Avatar** (ou **Home**) ▸ **Import 3D** ▸ choisis `assets/ChristmasCoin/ChristmasCoin.fbx` ▸ **Import**.
2. Laisse le modèle dans **Workspace**, avec son nom `ChristmasCoin`.

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v173.ChristmasCoin173)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v173.ChristmasCoin173)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v173.ChristmasCoin173)("uninstall")`.
La pièce retourne alors dans Workspace.

## Ce que fait l'installeur
- Il crée le dossier **ReplicatedStorage ▸ ChristmasEventAssets** s'il manque.
- Il y range **Workspace ▸ ChristmasCoin**.
- Si la pièce est déjà dans le dossier, il ne touche à rien.
- S'il ne trouve pas la pièce dans Workspace, il affiche `[ERREUR]` : fais l'Import 3D, puis relance.

## Après
- Ouvre le MeshPart ▸ **SurfaceAppearance**. Vérifie Color, Normal, Roughness et Metalness (dossier `assets/ChristmasCoin/textures/`).
- Mets `Coin_Emissive.png` dans **Emissive Mask** pour la lueur.
- Pour avoir la nouvelle icône bleu ciel dans l'interface : upload `assets/ChristmasCoin/ChristmasCoin_icon.png`, puis remplace l'ID de `C.Coin.Icon` dans CHRISTMAS_EVENT_CONFIG.
- **Publie le jeu.**
