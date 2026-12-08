# v139 — Fixes139 : 1re personne sans tête visible (sans arme / avec la faux), Settings mobile pleine hauteur, mode AFK qui économise vraiment

> ✅ **À installer APRÈS la v138** (ordre : … → v137 → v138 → v139).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v139.Fixes139)("check")
require(game.ServerStorage.INSTALLERS_v139.Fixes139)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v139.Fixes139)("uninstall")` (ou Ctrl+Z). Tout revient comme en v138.
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.

Ces changements sont 100 % côté client :
- pas de points gagnés ou perdus ;
- rien d'envoyé au serveur ;
- pas de boucle permanente (la seule boucle n'existe que pendant la 1re personne).

## 1. 1re personne : plus de tête ni d'accessoires dans la caméra (sans arme ET avec la faux)

**Pourquoi la v138 ne suffisait pas :**
- La v138 a corrigé la caméra des **armes à feu** (WeaponController).
- La **faux** n'est pas une arme du système d'armes. Sans arme comme avec la faux, c'est un autre script qui tient la caméra : **ArenaViewKeeper**.
- Ce script cachait chaque pièce du perso **une seule fois**. Ensuite, la caméra de Roblox la réaffichait dans deux cas :
  - quand les accessoires arrivent au respawn ;
  - quand on met la faux en main.
- Résultat : la tête et les accessoires restaient visibles dans ta caméra.

**Maintenant :**
- La liste des pièces du perso est tenue à jour.
- À chaque image, juste après la caméra de Roblox, tout ce qui a été réaffiché est **recaché**.
- La **faux reste visible** devant toi.
- Hors 1re personne, rien ne tourne.

| Script | Modif |
|---|---|
| StarterPlayerScripts ▸ **ArenaViewKeeper** | U1 : nouvelle façon de cacher le perso en 1re personne (sans arme / faux). |

## 2. Settings sur mobile : pleine hauteur, comme le panneau Streak

- Le panneau prend **toute la hauteur de l'écran**, avec 12 px en haut et en bas, comme le panneau Streak.
- La **largeur ne grandit pas** : elle reste limitée pour ne **pas passer sur les boutons noirs de Roblox**, en haut à gauche. Toute la place gagnée sert à rallonger la liste.
- **En-tête plus compact** : le titre, le bouton X et les onglets sont plus petits, et la liste commence 28 px plus haut.
- **Bas plus compact** : les boutons PROFILE / FEEDBACK et SAVE / CANCEL sont moins hauts et plus collés au bord.
- **PC et console : rien ne change.**

Studio : avec le téléphone simulé, ça marche pareil. Le mode compact s'active aussi quand l'écran fait moins de 560 px de haut.

| Script | Modif |
|---|---|
| StarterPlayerScripts ▸ **SettingsUI** | U2 : nouvelle taille du panneau sur mobile. U3, U4 : mode compact en haut et en bas, mobile seulement. |

## 3. Mode AFK : il économise vraiment

**Ce qui se passait :** le monde 3D était **déjà coupé** derrière l'écran noir. Il n'était plus dessiné du tout, donc c'est bien plus qu'un simple calque.
Mais **toutes les autres interfaces** restaient allumées derrière l'écran AFK et étaient redessinées à chaque image : HUD, boutons, inventaire, chat et liste des joueurs de Roblox.

**Maintenant, pendant l'AFK :**
- toutes les autres interfaces du jeu sont **éteintes** ;
- le **chat**, la **liste des joueurs** et le **menu des emotes** de Roblox sont éteints ;
- au réveil, tout est remis **exactement comme avant**. Si le jeu voulait afficher une interface pendant l'AFK, elle s'affiche au réveil.
- Les boutons de déplacement de Roblox ne sont pas touchés.

| Script | Modif |
|---|---|
| StarterPlayerScripts ▸ **AFKPowerSaver** | U5 à U7 : interfaces éteintes pendant l'AFK, puis remises. |

**Limite de Roblox :** un jeu ne peut pas baisser les images par seconde ni la qualité graphique depuis un script. Seul le joueur peut le faire, dans les paramètres de Roblox. On coupe donc tout ce qu'un jeu a le droit de couper : le monde 3D, les ombres et effets de lumière, et maintenant les interfaces.
