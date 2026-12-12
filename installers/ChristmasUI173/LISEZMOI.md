# 🎄 v173 — ChristmasUI173 : boutons et cadre des points du pass de Noël

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v173.ChristmasUI173)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v173.ChristmasUI173)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v173.ChristmasUI173)("uninstall")` (ou Ctrl+Z).
Ensuite : **publie le jeu**.

**Modifié :** StarterPlayer ▸ StarterPlayerScripts ▸ **ChristmasEvent_Client** (10 retouches, repère `[ChristmasUI173]`).

## Ce qui change
**Boutons :** ils ont repris les couleurs du pass Halloween.
| Bouton | Avant | Maintenant |
|---|---|---|
| GET COINS ▶ | doré | violet |
| Skip Tier | doré | vert |
| Onglet ouvert (Rewards / Quests) | doré | vert |
| Carte suivante achetable | doré | vert |
| Carte déjà à toi | doré foncé | vert |
| Quête prête à réclamer | doré | vert |
| Bouton Robux d'une quête | doré | orange |
| AWESOME! | doré | vert |

**Cadre des points (en haut à droite) :**
- Il n'a plus de contour rouge.
- Ses coins sont droits, pas arrondis.
- Il s'efface en fondu à gauche et à droite.

## Les nouvelles images (à uploader toi-même)
Elles sont dans `assets/ChristmasUI/`. Pour chaque image : **Asset Manager ▸ Import** (ou Creator Dashboard ▸ Decals), puis copie son ID.
Colle ensuite les ID dans **ReplicatedStorage ▸ CHRISTMAS_EVENT_CONFIG ▸ C.UI** :
```lua
PanelImage = "ID de ChristmasPanel.png",
CardBackgrounds = {
	common = "ID de ChristmasCard_common.png",
	rare = "ID de ChristmasCard_rare.png",
	epic = "ID de ChristmasCard_epic.png",
	legendary = "ID de ChristmasCard_legendary.png",
	mythic = "ID de ChristmasCard_legendary.png",
},
Logo = "ID de ta tête avec le bonnet de Noël",
```
Tant que `PanelImage` est vide, le pass garde l'ancien fond dessiné en jeu.
